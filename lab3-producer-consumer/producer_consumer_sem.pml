/* ========================================
 * 実習3: プロデューサー・コンシューマー問題（セマフォ版）
 * ファイル: lab3-producer-consumer/producer_consumer_sem.pml
 * 
 * 目標:
 * - セマフォによる同期制御
 * - 従来的な同期手法の理解
 * - チャネル版との比較
 * ======================================== */

#define BUFFER_SIZE 3
#define NUM_ITEMS 5

/* 有界バッファ */
int buffer[BUFFER_SIZE];
int in = 0;    /* 次の生産位置 */
int out = 0;   /* 次の消費位置 */

/* セマフォ */
int empty = BUFFER_SIZE;  /* 空きスロット数 */
int full = 0;             /* 埋まっているスロット数 */
bool mutex = true;        /* 相互排除用 */

/* 統計 */
int produced_items = 0;
int consumed_items = 0;

/* セマフォ操作のマクロ */
#define P(sem) atomic { sem > 0 -> sem-- }  /* wait/down操作 */
#define V(sem) atomic { sem++ }              /* signal/up操作 */

proctype producer_sem() {
    int item;
    int i;
    
    printf("Producer (Semaphore) started\n");
    
    for (i : 1 .. NUM_ITEMS) {
        item = i * 10;
        printf("Producer: creating item %d\n", item);
        
        /* 空きスロットを待つ */
        P(empty);
        printf("Producer: acquired empty slot\n");
        
        /* 相互排除でバッファアクセス */
        P(mutex);
        printf("Producer: entered critical section\n");
        
        /* バッファに追加 */
        buffer[in] = item;
        printf("Producer: placed item %d at position %d\n", item, in);
        in = (in + 1) % BUFFER_SIZE;
        produced_items++;
        
        /* クリティカルセクション終了 */
        V(mutex);
        printf("Producer: left critical section\n");
        
        /* アイテム数を増やす */
        V(full);
        printf("Producer: signaled full (item %d produced)\n", item);
    }
    
    printf("Producer: finished producing %d items\n", NUM_ITEMS);
}

proctype consumer_sem() {
    int item;
    int i;
    
    printf("Consumer (Semaphore) started\n");
    
    for (i : 1 .. NUM_ITEMS) {
        printf("Consumer: waiting for item\n");
        
        /* アイテムがあるまで待つ */
        P(full);
        printf("Consumer: found available item\n");
        
        /* 相互排除でバッファアクセス */
        P(mutex);
        printf("Consumer: entered critical section\n");
        
        /* バッファから取得 */
        item = buffer[out];
        printf("Consumer: took item %d from position %d\n", item, out);
        out = (out + 1) % BUFFER_SIZE;
        consumed_items++;
        
        /* クリティカルセクション終了 */
        V(mutex);
        printf("Consumer: left critical section\n");
        
        /* 空きスロットを増やす */
        V(empty);
        printf("Consumer: signaled empty (item %d consumed)\n", item);
        
        /* 消費処理 */
        printf("Consumer: processing item %d\n", item);
    }
    
    printf("Consumer: finished consuming %d items\n", NUM_ITEMS);
}

init {
    printf("Producer-Consumer Problem (Semaphore Version)\n");
    printf("Buffer size: %d, Total items: %d\n", BUFFER_SIZE, NUM_ITEMS);
    printf("Initial semaphore values:\n");
    printf("  empty = %d, full = %d, mutex = %d\n", empty, full, mutex);
    printf("=============================================\n");
    
    run producer_sem();
    run consumer_sem();
    
    /* 両プロセスの終了を待機 */
    (_nr_pr == 1);
    
    printf("\n=== Final Results ===\n");
    printf("Items produced: %d\n", produced_items);
    printf("Items consumed: %d\n", consumed_items);
    printf("Final semaphore values:\n");
    printf("  empty = %d, full = %d, mutex = %d\n", empty, full, mutex);
    
    /* バッファの内容を表示 */
    printf("Final buffer state:\n");
    int j;
    for (j : 0 .. BUFFER_SIZE-1) {
        printf("  buffer[%d] = %d\n", j, buffer[j]);
    }
    
    /* 正当性検証 */
    assert(produced_items == NUM_ITEMS);
    assert(consumed_items == NUM_ITEMS);
    assert(empty == BUFFER_SIZE);  /* 全スロットが空 */
    assert(full == 0);             /* 埋まっているスロットなし */
    assert(mutex == true);         /* mutexが解放されている */
    
    printf("Semaphore version test passed!\n");
}

/* ========================================
 * デッドロック発生例（セマフォの順序ミス）
 * ファイル: lab3-producer-consumer/deadlock_semaphore.pml
 * ======================================== */

/* 故意にセマフォ操作を間違えた版 */
proctype buggy_producer() {
    int item = 999;
    
    printf("Buggy Producer: starting\n");
    
    /* 間違った順序: mutexを先に取る */
    P(mutex);
    printf("Buggy Producer: got mutex first (WRONG!)\n");
    
    P(empty);  /* この時点でデッドロック可能性 */
    printf("Buggy Producer: got empty slot\n");
    
    buffer[in] = item;
    in = (in + 1) % BUFFER_SIZE;
    
    V(mutex);
    V(full);
    
    printf("Buggy Producer: finished\n");
}

proctype buggy_consumer() {
    int item;
    
    printf("Buggy Consumer: starting\n");
    
    /* 間違った順序: mutexを先に取る */
    P(mutex);
    printf("Buggy Consumer: got mutex first (WRONG!)\n");
    
    P(full);   /* この時点でデッドロック可能性 */
    printf("Buggy Consumer: got full slot\n");
    
    item = buffer[out];
    out = (out + 1) % BUFFER_SIZE;
    
    V(mutex);
    V(empty);
    
    printf("Buggy Consumer: finished with item %d\n", item);
}

/* デッドロック例を実行する場合のinit
   （上記のinitをコメントアウトして使用）
init {
    printf("Deadlock Example (Wrong Semaphore Order)\n");
    printf("=========================================\n");
    
    run buggy_producer();
    run buggy_consumer();
    
    // このinitは終了しない可能性がある（デッドロック）
}
*/
