/* ========================================
 * 実習4: デッドロック回避版
 * ファイル: lab4-deadlock/deadlock_free.pml
 * 
 * 目標:
 * - デッドロック回避戦略の実装
 * - 順序付きロックによる解決
 * - 回避策の検証
 * ======================================== */

bool lock1 = true;
bool lock2 = true;
bool process1_done = false;
bool process2_done = false;

/* ========================================
 * 解決策1: 順序付きロック取得
 * 全プロセスが同じ順序でロックを取得
 * ======================================== */

proctype ordered_process1() {
    printf("OrderedProcess1: starting\n");
    
    /* 常にlock1 -> lock2の順序で取得 */
    printf("OrderedProcess1: acquiring lock1 first\n");
    atomic { lock1 -> lock1 = false; }
    printf("OrderedProcess1: got lock1\n");
    
    printf("OrderedProcess1: acquiring lock2 second\n");
    atomic { lock2 -> lock2 = false; }
    printf("OrderedProcess1: got lock2\n");
    
    /* 両方のロックを使った作業 */
    printf("OrderedProcess1: working with both locks\n");
    skip;
    
    /* 逆順で解放 */
    printf("OrderedProcess1: releasing lock2\n");
    lock2 = true;
    printf("OrderedProcess1: releasing lock1\n");
    lock1 = true;
    
    printf("OrderedProcess1: finished\n");
    process1_done = true;
}

proctype ordered_process2() {
    printf("OrderedProcess2: starting\n");
    
    /* 同じ順序: lock1 -> lock2 */
    printf("OrderedProcess2: acquiring lock1 first\n");
    atomic { lock1 -> lock1 = false; }
    printf("OrderedProcess2: got lock1\n");
    
    printf("OrderedProcess2: acquiring lock2 second\n");
    atomic { lock2 -> lock2 = false; }
    printf("OrderedProcess2: got lock2\n");
    
    /* 両方のロックを使った作業 */
    printf("OrderedProcess2: working with both locks\n");
    skip;
    
    /* 逆順で解放 */
    printf("OrderedProcess2: releasing lock2\n");
    lock2 = true;
    printf("OrderedProcess2: releasing lock1\n");
    lock1 = true;
    
    printf("OrderedProcess2: finished\n");
    process2_done = true;
}

init {
    printf("Deadlock-Free Solution: Ordered Lock Acquisition\n");
    printf("===============================================\n");
    printf("Both processes acquire locks in the same order: lock1 -> lock2\n");
    printf("This prevents circular wait condition.\n");
    printf("===============================================\n");
    
    run ordered_process1();
    run ordered_process2();
    
    /* 両方のプロセスが正常終了するはず */
    (process1_done && process2_done);
    
    printf("\n=== Success! ===\n");
    printf("Both processes completed without deadlock\n");
    printf("Locks are properly released\n");
    
    /* 最終状態の確認 */
    assert(lock1 == true);
    assert(lock2 == true);
    assert(process1_done == true);
    assert(process2_done == true);
    
    printf("All assertions passed - deadlock prevention successful!\n");
}

/* ========================================
 * 解決策2: タイムアウト付きロック取得
 * ======================================== */

#define TIMEOUT 3
bool timeout_lock1 = true;
bool timeout_lock2 = true;
bool timeout_process1_done = false;
bool timeout_process2_done = false;

proctype timeout_process1() {
    int attempts = 0;
    bool got_lock1 = false, got_lock2 = false;
    
    printf("TimeoutProcess1: starting with timeout strategy\n");
    
    do
    :: attempts < TIMEOUT ->
        printf("TimeoutProcess1: attempt %d\n", attempts + 1);
        
        /* lock1を取得 */
        if
        :: timeout_lock1 == true ->
            timeout_lock1 = false;
            got_lock1 = true;
            printf("TimeoutProcess1: got lock1\n");
        :: else ->
            printf("TimeoutProcess1: lock1 busy, retrying\n");
            attempts++;
            skip;  /* 少し待つ */
            continue;
        fi
        
        /* lock2を取得 */
        if
        :: timeout_lock2 == true ->
            timeout_lock2 = false;
            got_lock2 = true;
            printf("TimeoutProcess1: got lock2\n");
            break;  /* 成功 */
        :: else ->
            printf("TimeoutProcess1: lock2 busy, releasing lock1 and retrying\n");
            timeout_lock1 = true;  /* lock1を解放 */
            got_lock1 = false;
            attempts++;
            skip;  /* 少し待つ */
        fi
        
    :: attempts >= TIMEOUT ->
        printf("TimeoutProcess1: timeout reached, giving up\n");
        break;
    od;
    
    if
    :: got_lock1 && got_lock2 ->
        printf("TimeoutProcess1: working with both locks\n");
        skip;
        
        timeout_lock2 = true;
        timeout_lock1 = true;
        printf("TimeoutProcess1: released both locks\n");
    :: else ->
        printf("TimeoutProcess1: failed to acquire both locks\n");
        if
        :: got_lock1 -> timeout_lock1 = true;
        :: else -> skip;
        fi
    fi
    
    timeout_process1_done = true;
    printf("TimeoutProcess1: finished\n");
}

proctype timeout_process2() {
    int attempts = 0;
    bool got_lock2 = false, got_lock1 = false;
    
    printf("TimeoutProcess2: starting with timeout strategy\n");
    
    do
    :: attempts < TIMEOUT ->
        printf("TimeoutProcess2: attempt %d\n", attempts + 1);
        
        /* lock2を取得 */
        if
        :: timeout_lock2 == true ->
            timeout_lock2 = false;
            got_lock2 = true;
            printf("TimeoutProcess2: got lock2\n");
        :: else ->
            printf("TimeoutProcess2: lock2 busy, retrying\n");
            attempts++;
            skip;
            continue;
        fi
        
        /* lock1を取得 */
        if
        :: timeout_lock1 == true ->
            timeout_lock1 = false;
            got_lock1 = true;
            printf("TimeoutProcess2: got lock1\n");
            break;  /* 成功 */
        :: else ->
            printf("TimeoutProcess2: lock1 busy, releasing lock2 and retrying\n");
            timeout_lock2 = true;  /* lock2を解放 */
            got_lock2 = false;
            attempts++;
            skip;
        fi
        
    :: attempts >= TIMEOUT ->
        printf("TimeoutProcess2: timeout reached, giving up\n");
        break;
    od;
    
    if
    :: got_lock1 && got_lock2 ->
        printf("TimeoutProcess2: working with both locks\n");
        skip;
        
        timeout_lock1 = true;
        timeout_lock2 = true;
        printf("TimeoutProcess2: released both locks\n");
    :: else ->
        printf("TimeoutProcess2: failed to acquire both locks\n");
        if
        :: got_lock2 -> timeout_lock2 = true;
        :: else -> skip;
        fi
    fi
    
    timeout_process2_done = true;
    printf("TimeoutProcess2: finished\n");
}

/* タイムアウト版を実行する場合のinit
   （上記のinitをコメントアウトして使用）
init {
    printf("Deadlock-Free Solution: Timeout Strategy\n");
    printf("=======================================\n");
    printf("Processes use timeout and retry with backoff\n");
    printf("=======================================\n");
    
    run timeout_process1();
    run timeout_process2();
    
    (timeout_process1_done && timeout_process2_done);
    
    printf("\n=== Timeout Strategy Completed ===\n");
    printf("Both processes finished (may or may not have succeeded)\n");
}
*/

/* ========================================
 * 検証コマンド例:
 * 
 * デッドロックフリーの確認:
 * spin -a deadlock_free.pml
 * gcc -o pan pan.c
 * ./pan -l
 * 
 * 全状態探索:
 * ./pan -a
 * 
 * 統計情報:
 * ./pan -n
 * 
 * 比較のため、元のデッドロック版と実行時間/状態数を比較:
 * time ./pan
 * ======================================== */
