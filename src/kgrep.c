#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/stat.h>

enum { NAIVE, KMP, BM };

long read_calls = 0;
int algo;
const char *p;
int m;
int *kmp_table;
int bm_shift[256];

void prepare(void) {
    if (algo == KMP) {
        kmp_table = malloc(m * sizeof(int));
        kmp_table[0] = 0;
        int len = 0, i = 1;
        while (i < m) {
            if (p[i] == p[len]) {
                len++;
                kmp_table[i] = len;
                i++;
            } else if (len > 0) {
                len = kmp_table[len - 1];
            } else {
                kmp_table[i] = 0;
                i++;
            }
        }
    } else if (algo == BM) {
        for (int c = 0; c < 256; c++) {
            bm_shift[c] = m;
        }
        for (int i = 0; i < m - 1; i++) {
            bm_shift[(unsigned char)p[i]] = m - 1 - i;
        }
    }
}

long naive_core(const char *t, long len) {
    long matches = 0;
    for (long i = 0; i + m <= len; i++) {
        int j = 0;
        while (j < m && t[i + j] == p[j]) {
            j++;
        }
        if (j == m) {
            matches++;
        }
    }
    return matches;
}

long kmp_core(const char *t, long len, int *state) {
    long matches = 0;
    int j = *state;
    for (long i = 0; i < len; i++) {
        while (j > 0 && t[i] != p[j]) {
            j = kmp_table[j - 1];
        }
        if (t[i] == p[j]) {
            j++;
        }
        if (j == m) {
            matches++;
            j = kmp_table[j - 1];
        }
    }
    *state = j;
    return matches;
}

long bm_core(const char *t, long len) {
    long matches = 0;
    long i = 0;
    while (i + m <= len) {
        int j = m - 1;
        while (j >= 0 && t[i + j] == p[j]) {
            j--;
        }
        if (j < 0) {
            matches++;
        }
        i += bm_shift[(unsigned char)t[i + m - 1]];
    }
    return matches;
}

long search(const char *t, long len, int *state) {
    if (algo == NAIVE) {
        return naive_core(t, len);
    }
    if (algo == KMP) {
        return kmp_core(t, len, state);
    }
    return bm_core(t, len);
}

long search_read(int fd, int bufsize) {
    int overlap = (algo == KMP) ? 0 : m - 1;
    char *buf = malloc(bufsize + overlap);
    int keep = 0, state = 0;
    long matches = 0;
    ssize_t n;

    while ((n = read(fd, buf + keep, bufsize)) > 0) {
        read_calls++;
        long len = keep + n;
        matches += search(buf, len, &state);
        keep = (len < overlap) ? len : overlap;
        memmove(buf, buf + len - keep, keep);
    }

    if (n < 0) {
        perror("read");
        exit(1);
    }

    free(buf);
    return matches;
}

long search_mmap(int fd) {
    struct stat st;
    fstat(fd, &st);
    long size = st.st_size;
    if (size == 0) {
        return 0;
    }

    char *data = mmap(NULL, size, PROT_READ, MAP_PRIVATE, fd, 0);
    if (data == MAP_FAILED) {
        perror("mmap");
        exit(1);
    }

    int state = 0;
    long matches = search(data, size, &state);
    munmap(data, size);
    return matches;
}

int main(int argc, char *argv[]) {
    if (argc != 5) {
        printf("Usage: %s <naive|kmp|bm|auto> <buffer_size|mmap> <pattern> <file>\n", argv[0]);
        return 1;
    }

    if (strcmp(argv[1], "naive") == 0) {
        algo = NAIVE;
    } else if (strcmp(argv[1], "kmp") == 0) {
        algo = KMP;
    } else if (strcmp(argv[1], "auto") == 0) {
        algo = strlen(argv[3]) >= 10 ? BM : KMP;
    } else if (strcmp(argv[1], "bm") == 0) {
        algo = BM;
    } else {
        printf("Unknown algorithm: %s\n", argv[1]);
        return 1;
    }

    p = argv[3];
    m = strlen(p);
    if (m == 0) {
        printf("Pattern cannot be empty\n");
        return 1;
    }

    int fd = open(argv[4], O_RDONLY);
    if (fd < 0) {
        perror("open");
        return 1;
    }

    prepare();

    long matches;
    if (strcmp(argv[2], "mmap") == 0) {
        matches = search_mmap(fd);
    } else {
        int bufsize = atoi(argv[2]);
        if (bufsize <= 0) {
            printf("Invalid buffer size\n");
            return 1;
        }
        matches = search_read(fd, bufsize);
    }

    printf("read calls : %ld\n", read_calls);
    printf("matches    : %ld\n", matches);

    close(fd);
    return 0;
}
