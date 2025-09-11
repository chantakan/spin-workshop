/* ========================================
 * 実習3: プロデューサー・コンシューマー問題（チャネル版）
 * ファイル: lab3-producer-consumer/producer_consumer.pml
 * 
 * 目標:
 * - 有界バッファによる同期
 * - チャネルを使った通信
 * - デッドロック回避
 * ======================================== */

#define BUFFER_SIZE 3
#define NUM_ITEMS 5

/* 有界バッファ（チャネル） */
chan buffer = [BUFFER_SIZE] of {int};

/* 統計情報 */
int produced_count = 0;
int consumed_count = 0;
bool producer_finished = false;
bool consumer_finished = false;

proctype producer() {
    int item;
    int i;
    
    printf("Producer started\n");
    
    for (i : 1 .. NUM_ITEMS) {
        item = i * 10;  /* アイテムの値 */
        
        printf("Producer: trying to produce item %d\n", item);
        
        /* バッファに送信（バッファが満杯なら自動的にブロック） */
        buffer ! item;
        produced_count++;
        
        printf("Producer: produced item %d (total: %d)\n", item, produced_count);
        
        /* 生産間隔のシミュレート */
        skip;
    }
    
    printf("Producer: finished producing %d items\n", NUM_ITEMS);
    producer_finished = true;
}

proctype consumer() {
    int item;
    int i;
    
    printf("Consumer started\n");
    
    for (i : 1 .. NUM_ITEMS) {
        printf("Consumer: trying to consume item\n");
        
        /* バッファから受信（バッファが空なら自動的にブロック） */
        buffer ? item;
        consumed_count++;
        
        printf("Consumer: consumed item %d (total: %d)\n", item, consumed_count);
        
        /* 消費処理のシミュレート */
        skip;
    }
    
    printf("Consumer: finished consuming %d items\n", NUM_ITEMS);
    consumer_finished = true;
}

init {
    printf("Producer-Consumer Problem (Channel Version)\n");
    printf("Buffer size: %d, Total items: %d\n", BUFFER_SIZE, NUM_ITEMS);
    printf("============================================\n");
    
    /* プロデューサーとコンシューマーを並行実行 */
    run producer();
    run consumer();
    
    /* 両方のプロセスが終了するまで待機 */
    (producer_finished && consumer_finished);
    
    printf("\n=== Final Statistics ===\n");
    printf("Items produced: %d\n", produced_count);
    printf("Items consumed: %d\n", consumed_count);
    printf("Buffer length: %d\n", len(buffer));
    
    /* 正当性チェック */
    assert(produced_count == NUM_ITEMS);
    assert(consumed_count == NUM_ITEMS);
    assert(len(buffer) == 0);  /* バッファは空のはず */
    
    printf("All checks passed!\n");
}

/* ========================================
 * 複数プロデューサー・コンシューマー版
 * ファイル: lab3-producer-consumer/multi_producer_consumer.pml
 * ======================================== */

#define NUM_PRODUCERS 2
#define NUM_CONSUMERS 2
#define ITEMS_PER_PRODUCER 3

chan shared_buffer = [BUFFER_SIZE] of {int, byte};  /* {item_value, producer_id} */
int total_produced = 0;
int total_consumed = 0;
byte finished_producers = 0;
byte finished_consumers = 0;

proctype multi_producer(byte producer_id) {
    int item;
    int i;
    
    printf("Producer %d started\n", producer_id);
    
    for (i : 1 .. ITEMS_PER_PRODUCER) {
        item = producer_id * 100 + i;
        
        printf("Producer %d: producing item %d\n", producer_id, item);
        shared_buffer ! item, producer_id;
        
        atomic { total_produced++; }
        printf("Producer %d: produced item %d (total: %d)\n", 
               producer_id, item, total_produced);
    }
    
    finished_producers++;
    printf("Producer %d finished\n", producer_id);
}

proctype multi_consumer(byte consumer_id) {
    int item;
    byte from_producer;
    int i;
    
    printf("Consumer %d started\n", consumer_id);
    
    for (i : 1 .. ITEMS_PER_PRODUCER) {
        printf("Consumer %d: waiting for item\n", consumer_id);
        shared_buffer ? item, from_producer;
        
        atomic { total_consumed++; }
        printf("Consumer %d: consumed item %d from Producer %d (total: %d)\n", 
               consumer_id, item, from_producer, total_consumed);
    }
    
    finished_consumers++;
    printf("Consumer %d finished\n", consumer_id);
}

/* 複数プロデューサー・コンシューマーを実行する場合のinit
   （上記のinitをコメントアウトして使用）
init {
    printf("Multi-Producer Multi-Consumer Problem\n");
    printf("Producers: %d, Consumers: %d, Items per producer: %d\n", 
           NUM_PRODUCERS, NUM_CONSUMERS, ITEMS_PER_PRODUCER);
    printf("==================================================\n");
    
    byte i;
    
    // プロデューサーを起動
    for (i : 0 .. NUM_PRODUCERS-1) {
        run multi_producer(i);
    }
    
    // コンシューマーを起動
    for (i : 0 .. NUM_CONSUMERS-1) {
        run multi_consumer(i);
    }
    
    // 全プロセスの終了を待機
    (finished_producers == NUM_PRODUCERS && finished_consumers == NUM_CONSUMERS);
    
    printf("\n=== Final Statistics ===\n");
    printf("Total produced: %d\n", total_produced);
    printf("Total consumed: %d\n", total_consumed);
    printf("Expected total: %d\n", NUM_PRODUCERS * ITEMS_PER_PRODUCER);
    
    assert(total_produced == NUM_PRODUCERS * ITEMS_PER_PRODUCER);
    assert(total_consumed == NUM_CONSUMERS * ITEMS_PER_PRODUCER);
    assert(total_produced == total_consumed);
    
    printf("Multi-producer consumer test passed!\n");
}
*/
