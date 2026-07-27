/*
 * Whisper SDK — C 使用示例
 * 编译: gcc -o example example.c whisper_sdk.c -lcurl -lssl -lcrypto
 */

#include <stdio.h>
#include <string.h>
#include <unistd.h>  /* sleep(); Windows 用 Sleep() from <windows.h> */
#include "whisper_sdk.h"

/* 简易硬件指纹 (示例: 取主机名哈希) */
static void get_hwid(char *out, size_t out_size) {
    char hostname[256] = {0};
    gethostname(hostname, sizeof(hostname));
    /* 简单哈希成 32 字符十六进制 */
    unsigned int hash = 5381;
    for (int i = 0; hostname[i]; i++)
        hash = ((hash << 5) + hash) + (unsigned char)hostname[i];
    snprintf(out, out_size, "%08x%08x%08x%08x",
             hash, hash ^ 0xDEADBEEF, hash ^ 0xCAFEBABE, hash ^ 0x12345678);
}

int main(void) {
    /* ── 配置 ────────────────────────────────────────── */
    const char *BASE_URL    = "https://commu.fun";
    const char *INSTANCE_ID = "your-instance-id";
    const char *SECRET_KEY  = "your-secret-key";
    const char *CARD_KEY    = "ABCD1234EFGH5678IJKL9012";

    /* ── 初始化 ──────────────────────────────────────── */
    whisper_client_t client;
    whisper_init(&client, BASE_URL, INSTANCE_ID, SECRET_KEY);

    char hwid[65];
    get_hwid(hwid, sizeof(hwid));

    /* ── 激活 ────────────────────────────────────────── */
    whisper_activate_result_t result;
    int ret = whisper_activate(&client, CARD_KEY, hwid, &result);

    if (ret != 0) {
        printf("[ERROR] 激活失败: %s (code=%d)\n", result.msg, result.code);
        /*
         * 错误码说明:
         *   1 = 无效卡密
         *   2 = 卡密不属于该实例
         *   4 = 卡密已过期
         *   5 = 卡密已封禁
         *   6 = 卡密已绑定其他设备
         */
        return 1;
    }

    printf("[OK] 激活成功!\n");
    printf("  Lua 脚本: %s\n", result.lua_url);
    printf("  版本: %s\n", result.version);
    printf("  校验和: %s\n", result.checksum);
    printf("  更新策略: %s\n", result.update_policy);

    /* ── 心跳循环 (每 5 分钟) ────────────────────────── */
    while (1) {
        sleep(300);  /* Windows: Sleep(300000); */
        int hb = whisper_heartbeat(&client, CARD_KEY, hwid);
        if (hb == 0) {
            printf("[HEARTBEAT] OK\n");
        } else {
            printf("[HEARTBEAT] 失败 (code=%d)\n", hb);
            break;
        }
    }

    return 0;
}
