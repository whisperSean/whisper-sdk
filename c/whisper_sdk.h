/*
 * Whisper SDK — C 客户端头文件
 * 支持卡密激活 / 心跳保活，HMAC-SHA256 v2 签名防重放。
 *
 * 依赖: libcurl + openssl (链接: -lcurl -lssl -lcrypto)
 */

#ifndef WHISPER_SDK_H
#define WHISPER_SDK_H

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    char base_url[256];
    char instance_id[128];
    char secret_key[128];
    int timeout_seconds;
} whisper_client_t;

typedef struct {
    int code;
    char msg[256];
    char lua_url[512];
    char version[64];
    char checksum[128];
    char update_policy[32];
} whisper_activate_result_t;

/* 初始化客户端 */
void whisper_init(whisper_client_t *client,
                  const char *base_url,
                  const char *instance_id,
                  const char *secret_key);

/* 激活/验证卡密。返回 0 成功，非 0 为错误码 */
int whisper_activate(whisper_client_t *client,
                     const char *card_secret,
                     const char *hwid,
                     whisper_activate_result_t *result);

/* 心跳保活。返回 0 成功 */
int whisper_heartbeat(whisper_client_t *client,
                      const char *card_key,
                      const char *hwid);

#ifdef __cplusplus
}
#endif

#endif /* WHISPER_SDK_H */
