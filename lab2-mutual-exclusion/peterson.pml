/* ========================================
 * 実習2: ピーターソンアルゴリズムによる相互排除
 * ファイル: lab2-mutual-exclusion/peterson.pml
 * 
 * 目標:
 * - 相互排除アルゴリズムの実装
 * - 安全性の検証
 * - プロセス同期の理解
 * ======================================== */

bool flag[2] = {false, false};  /* 各プロセスの希望フラグ */
byte turn = 0;                  /* 順番を示す変数 */
byte critical_count = 0;        /* クリティカルセクション内のプロセス数 */
byte process_count = 0;         /* 実行されたプロセス数 */

proctype peterson(byte id) {
    byte other = 1 - id;
    byte rounds = 0;
    
    printf("Process %d started\n", id);
    
    do
    :: rounds < 3 ->  /* 3回実行 */
        printf("Process %d: attempting to enter critical section (round %d)\n", id, rounds);
        
        /* エントリーセクション（ピーターソンアルゴリズム） */
        flag[id] = true;
        printf("Process %d: set flag to true\n", id);
        
        turn = other;
        printf("Process %d: set turn to %d\n", id, other);
        
        /* 待機条件: 相手のフラグがfalseか、自分の順番まで待つ */
        (flag[other] == false || turn == id);
        printf("Process %d: entering critical section\n", id);
        
        /* クリティカルセクション */
critical:
        critical_count++;
        assert(critical_count == 1);  /* 相互排除の検証 */
        printf("Process %d: IN CRITICAL SECTION (count=%d)\n", id, critical_count);
        
        /* クリティカルセクションでの作業をシミュレート */
        printf("Process %d: working in critical section...\n", id);
        
        critical_count--;
        printf("Process %d: leaving critical section\n", id);
        
        /* エグジットセクション */
        flag[id] = false;
        printf("Process %d: set flag to false\n", id);
        
        /* 非クリティカルセクション */
        printf("Process %d: in non-critical section\n", id);
        rounds++;
        
    :: rounds >= 3 -> break;  /* 終了条件 */
    od;
    
    printf("Process %d finished\n", id);
    process_count++;
}

init {
    printf("Peterson's Algorithm for Mutual Exclusion\n");
    printf("==========================================\n");
    
    run peterson(0);
    run peterson(1);
    
    /* 両方のプロセスが終了するまで待機 */
    (process_count == 2);
    
    printf("\n=== Execution Complete ===\n");
    printf("Both processes finished successfully\n");
    printf("Mutual exclusion property maintained\n");
}

/* ========================================
 * 検証用の追加プロパティ
 * ======================================== */

/* デッドロックフリーダムの確認 */
never {  /* この状態に到達してはならない */
    do
    :: (flag[0] == true && flag[1] == true && 
        peterson[0]@critical == false && peterson[1]@critical == false) ->
        printf("ERROR: Both processes waiting indefinitely!\n");
        assert(false);
    :: else -> skip;
    od
}
