/* ========================================
 * 実習4: デッドロック検出
 * ファイル: lab4-deadlock/deadlock_example.pml
 * 
 * 目標:
 * - デッドロック発生メカニズムの理解
 * - SPINによる自動デッドロック検出
 * - 反例トレースの分析
 * ======================================== */

/* 2つのリソース（ロック） */
bool lock1 = true;
bool lock2 = true;

/* プロセスの状態追跡 */
bool process1_finished = false;
bool process2_finished = false;

proctype process1() {
    printf("Process1: starting\n");
    
    /* まずlock1を取得 */
    printf("Process1: trying to acquire lock1\n");
    atomic { 
        lock1 -> lock1 = false; 
    }
    printf("Process1: acquired lock1\n");
    
    /* 少し待つ（他のプロセスがlock2を取る機会を与える） */
    printf("Process1: working with lock1...\n");
    skip;
    
    /* 次にlock2を取得しようとする */
    printf("Process1: trying to acquire lock2\n");
    atomic { 
        lock2 -> lock2 = false; 
    }
    printf("Process1: acquired lock2\n");
    
    /* 両方のロックを使った作業 */
    printf("Process1: working with both locks...\n");
    skip;
    
    /* ロックを解放 */
    printf("Process1: releasing locks\n");
    lock2 = true;
    lock1 = true;
    
    printf("Process1: finished\n");
    process1_finished = true;
}

proctype process2() {
    printf("Process2: starting\n");
    
    /* まずlock2を取得（Process1とは逆順） */
    printf("Process2: trying to acquire lock2\n");
    atomic { 
        lock2 -> lock2 = false; 
    }
    printf("Process2: acquired lock2\n");
    
    /* 少し待つ */
    printf("Process2: working with lock2...\n");
    skip;
    
    /* 次にlock1を取得しようとする */
    printf("Process2: trying to acquire lock1\n");
    atomic { 
        lock1 -> lock1 = false; 
    }
    printf("Process1: acquired lock1\n");
    
    /* 両方のロックを使った作業 */
    printf("Process2: working with both locks...\n");
    skip;
    
    /* ロックを解放 */
    printf("Process2: releasing locks\n");
    lock1 = true;
    lock2 = true;
    
    printf("Process2: finished\n");
    process2_finished = true;
}

init {
    printf("Deadlock Example: Two Processes, Two Locks\n");
    printf("==========================================\n");
    printf("Process1: lock1 -> lock2\n");
    printf("Process2: lock2 -> lock1 (OPPOSITE ORDER!)\n");
    printf("This creates a potential deadlock situation.\n");
    printf("==========================================\n");
    
    run process1();
    run process2();
    
    /* 理想的には両方のプロセスが終了するはず */
    /* しかし、デッドロックが発生する可能性がある */
    (process1_finished && process2_finished);
    
    printf("\n=== If you see this, no deadlock occurred ===\n");
    printf("Both processes finished successfully\n");
}

/* ========================================
 * より確実にデッドロックを発生させる版
 * ======================================== */

proctype definite_deadlock1() {
    printf("DefiniteDeadlock1: starting\n");
    
    /* lock1を取得 */
    atomic { lock1 -> lock1 = false; }
    printf("DefiniteDeadlock1: got lock1\n");
    
    /* 他のプロセスがlock2を取得する時間を与える */
    !(lock2);  /* lock2が取得されるまで待つ */
    
    /* lock2を取得しようとする（デッドロック） */
    printf("DefiniteDeadlock1: trying to get lock2...\n");
    atomic { lock2 -> lock2 = false; }
    printf("DefiniteDeadlock1: got lock2 (this should not print)\n");
    
    /* 解放 */
    lock2 = true;
    lock1 = true;
    printf("DefiniteDeadlock1: finished\n");
}

proctype definite_deadlock2() {
    printf("DefiniteDeadlock2: starting\n");
    
    /* lock2を取得 */
    atomic { lock2 -> lock2 = false; }
    printf("DefiniteDeadlock2: got lock2\n");
    
    /* 他のプロセスがlock1を取得する時間を与える */
    !(lock1);  /* lock1が取得されるまで待つ */
    
    /* lock1を取得しようとする（デッドロック） */
    printf("DefiniteDeadlock2: trying to get lock1...\n");
    atomic { lock1 -> lock1 = false; }
    printf("DefiniteDeadlock2: got lock1 (this should not print)\n");
    
    /* 解放 */
    lock1 = true;
    lock2 = true;
    printf("DefiniteDeadlock2: finished\n");
}

/* 確実にデッドロックを発生させる場合のinit
   （上記のinitをコメントアウトして使用）
init {
    printf("Definite Deadlock Example\n");
    printf("=========================\n");
    
    run definite_deadlock1();
    run definite_deadlock2();
    
    // このコードは決して到達されない
    printf("ERROR: This should never be reached!\n");
    assert(false);
}
*/

/* ========================================
 * 検証コマンド例:
 * 
 * 基本的なデッドロック検出:
 * spin -a deadlock_example.pml
 * gcc -o pan pan.c
 * ./pan -l
 * 
 * 詳細な検証:
 * ./pan -l -v
 * 
 * 反例トレースの表示:
 * spin -t -p deadlock_example.pml
 * 
 * 統計情報の表示:
 * ./pan -l -n
 * ======================================== */
