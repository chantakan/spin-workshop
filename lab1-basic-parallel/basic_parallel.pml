/* ========================================
 * 実習1: 基本的な並行プロセス
 * ファイル: lab1-basic-parallel/basic_parallel.pml
 * 
 * 目標:
 * - SPINの基本的な使い方を学習
 * - 並行実行の非決定性を観察
 * - 共有変数への競合アクセスを理解
 * ======================================== */

int counter = 0;
int total_operations = 0;

proctype Process1() {
    int i;
    int local_counter;
    
    printf("Process1 started\n");
    
    for (i : 1 .. 3) {
        /* 共有変数を読み取り */
        local_counter = counter;
        printf("Process1: read counter = %d\n", local_counter);
        
        /* 何らかの処理（増加） */
        local_counter++;
        
        /* 共有変数に書き戻し */
        counter = local_counter;
        printf("Process1: wrote counter = %d\n", counter);
        
        total_operations++;
    }
    
    printf("Process1 finished\n");
}

proctype Process2() {
    int j;
    int local_counter;
    
    printf("Process2 started\n");
    
    for (j : 1 .. 3) {
        /* 共有変数を読み取り */
        local_counter = counter;
        printf("Process2: read counter = %d\n", local_counter);
        
        /* 何らかの処理（減少） */
        local_counter--;
        
        /* 共有変数に書き戻し */
        counter = local_counter;
        printf("Process2: wrote counter = %d\n", counter);
        
        total_operations++;
    }
    
    printf("Process2 finished\n");
}

init {
    printf("Starting basic parallel example\n");
    printf("Initial counter = %d\n", counter);
    
    /* 2つのプロセスを並行実行 */
    run Process1();
    run Process2();
    
    /* 全プロセスの終了を待機 */
    (_nr_pr == 1);  /* initプロセスのみが残っている状態 */
    
    printf("Final counter = %d\n", counter);
    printf("Total operations = %d\n", total_operations);
    printf("Expected final counter = 0 (if no race condition)\n");
}
