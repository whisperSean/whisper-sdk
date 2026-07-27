/*
 * Whisper SDK — C 客户端实现
 * 依赖: libcurl + openssl
 * 编译: gcc -o example example.c whisper_sdk.c -lcurl -lssl -lcrypto
 */

#include "whisper_sdk.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <curl/curl.h>
#include <openssl/hmac.h>
#include <openssl/sha.h>
#include <openssl/rand.h>

/* ─── 内部工具函数 ─────────────────────────────────────── */

static void bytes_to_hex(const unsigned char *in, size_t len, char *out) {
    for (size_t i = 0; i < len; i++)
        sprintf(out + i * 2, "%02x", in[i]);
    out[len * 2] = '\0';
}

static void sha256_hex(const char *data, size_t len, char out[65]) {
    unsigned char hash[SHA256_DIGEST_LENGTH];
    SHA256((const unsigned char *)data, len, hash);
    bytes_to_hex(hash, SHA256_DIGEST_LENGTH, out);
}

static void hmac_sha256_hex(const char *key, const char *message, char out[65]) {
    unsigned char result[EVP_MAX_MD_SIZE];
    unsigned int result_len = 0;
    HMAC(EVP_sha256(),
         key, (int)strlen(key),
         (const unsigned char *)message, strlen(message),
         result, &result_len);
    bytes_to_hex(result, result_len, out);
}

static void generate_nonce(char out[33]) {
    unsigned char buf[16];
    RAND_bytes(buf, sizeof(buf));
    bytes_to_hex(buf, 16, out);
}

/* ─── cURL 回调 ────────────────────────────────────────── */

typedef struct {
    char *data;
    size_t size;
} response_buf_t;

static size_t write_callback(void *ptr, size_t size, size_t nmemb, void *userdata) {
    response_buf_t *buf = (response_buf_t *)userdata;
    size_t total = size * nmemb;
    buf->data = realloc(buf->data, buf->size + total + 1);
    if (!buf->data) return 0;
    memcpy(buf->data + buf->size, ptr, total);
    buf->size += total;
    buf->data[buf->size] = '\0';
    return total;
}

/* ─── 简易 JSON 解析 (仅提取字符串/整数值，不依赖第三方库) ── */

static int json_get_int(const char *json, const char *key) {
    char pattern[128];
    snprintf(pattern, sizeof(pattern), "\"%s\":", key);
    const char *p = strstr(json, pattern);
    if (!p) return -999;
    p += strlen(pattern);
    while (*p == ' ' || *p == '\t') p++;
    return atoi(p);
}

static void json_get_str(const char *json, const char *key, char *out, size_t out_size) {
    out[0] = '\0';
    char pattern[128];
    snprintf(pattern, sizeof(pattern), "\"%s\":\"", key);
    const char *p = strstr(json, pattern);
    if (!p) return;
    p += strlen(pattern);
    size_t i = 0;
    while (*p && *p != '"' && i < out_size - 1) {
        out[i++] = *p++;
    }
    out[i] = '\0';
}

/* ─── 公开 API ─────────────────────────────────────────── */

void whisper_init(whisper_client_t *client,
                  const char *base_url,
                  const char *instance_id,
                  const char *secret_key) {
    memset(client, 0, sizeof(*client));
    strncpy(client->base_url, base_url, sizeof(client->base_url) - 1);
    strncpy(client->instance_id, instance_id, sizeof(client->instance_id) - 1);
    strncpy(client->secret_key, secret_key, sizeof(client->secret_key) - 1);
    client->timeout_seconds = 10;
    /* 去尾斜杠 */
    size_t len = strlen(client->base_url);
    if (len > 0 && client->base_url[len - 1] == '/')
        client->base_url[len - 1] = '\0';
}

static int do_post(whisper_client_t *client, const char *path,
                   const char *body, int use_sign, char **resp_out) {
    CURL *curl = curl_easy_init();
    if (!curl) return -1;

    char url[512];
    snprintf(url, sizeof(url), "%s%s", client->base_url, path);

    struct curl_slist *headers = NULL;
    headers = curl_slist_append(headers, "Content-Type: application/json");

    if (use_sign) {
        char timestamp[32], nonce[33], body_hash[65], signature[65];
        snprintf(timestamp, sizeof(timestamp), "%ld", (long)time(NULL));
        generate_nonce(nonce);
        sha256_hex(body, strlen(body), body_hash);

        char message[2048];
        snprintf(message, sizeof(message), "POST\n%s\n%s\n%s\n%s",
                 path, timestamp, nonce, body_hash);
        hmac_sha256_hex(client->secret_key, message, signature);

        char hdr[256];
        snprintf(hdr, sizeof(hdr), "x-timestamp: %s", timestamp);
        headers = curl_slist_append(headers, hdr);
        snprintf(hdr, sizeof(hdr), "x-nonce: %s", nonce);
        headers = curl_slist_append(headers, hdr);
        snprintf(hdr, sizeof(hdr), "x-signature: %s", signature);
        headers = curl_slist_append(headers, hdr);
    }

    response_buf_t resp = {NULL, 0};

    curl_easy_setopt(curl, CURLOPT_URL, url);
    curl_easy_setopt(curl, CURLOPT_POSTFIELDS, body);
    curl_easy_setopt(curl, CURLOPT_HTTPHEADER, headers);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, write_callback);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &resp);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, (long)client->timeout_seconds);

    CURLcode res = curl_easy_perform(curl);
    curl_slist_free_all(headers);
    curl_easy_cleanup(curl);

    if (res != CURLE_OK) {
        free(resp.data);
        return -1;
    }
    *resp_out = resp.data;
    return 0;
}

int whisper_activate(whisper_client_t *client,
                     const char *card_secret,
                     const char *hwid,
                     whisper_activate_result_t *result) {
    memset(result, 0, sizeof(*result));

    char body[1024];
    snprintf(body, sizeof(body),
             "{\"card_secret\":\"%s\",\"instance_id\":\"%s\",\"hwid\":\"%s\"}",
             card_secret, client->instance_id, hwid);

    char *resp = NULL;
    if (do_post(client, "/api/v1/activate", body, 1, &resp) != 0) {
        result->code = -1;
        strncpy(result->msg, "Network error", sizeof(result->msg));
        return -1;
    }

    result->code = json_get_int(resp, "code");
    json_get_str(resp, "msg", result->msg, sizeof(result->msg));

    if (result->code == 0) {
        json_get_str(resp, "lua_url", result->lua_url, sizeof(result->lua_url));
        json_get_str(resp, "version", result->version, sizeof(result->version));
        json_get_str(resp, "checksum", result->checksum, sizeof(result->checksum));
        json_get_str(resp, "update_policy", result->update_policy, sizeof(result->update_policy));
    }

    free(resp);
    return result->code;
}

int whisper_heartbeat(whisper_client_t *client,
                      const char *card_key,
                      const char *hwid) {
    char body[512];
    if (hwid && hwid[0]) {
        snprintf(body, sizeof(body),
                 "{\"card_key\":\"%s\",\"hwid\":\"%s\"}", card_key, hwid);
    } else {
        snprintf(body, sizeof(body),
                 "{\"card_key\":\"%s\"}", card_key);
    }

    char *resp = NULL;
    if (do_post(client, "/api/v1/heartbeat", body, 0, &resp) != 0) {
        return -1;
    }

    int code = json_get_int(resp, "code");
    free(resp);
    return code;
}
