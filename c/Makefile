CC = gcc
CFLAGS = -Wall -Wextra -O2
LDFLAGS = -lcurl -lssl -lcrypto

TARGET = example
SRCS = example.c whisper_sdk.c

all: $(TARGET)

$(TARGET): $(SRCS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

clean:
	rm -f $(TARGET) *.o

.PHONY: all clean
