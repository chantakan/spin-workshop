/* ========================================
 * 実習1: 演習ファイル
 * ファイル: lab1-basic-parallel/exercises/race_condition.pml
 * 
 * 演習内容:
 * - より明確な競合状態の観察
 * - アトミック操作の効果を確認
 * ======================================== */

int shared_resource = 100;
int process1_total = 0;
int process2_total = 0;

proctype BankAccount1() {
    int i;
    int current_balance;
    int withdrawal = 10;
    
    for (i : 1 .. 5) {
        /* 非アトミックな操作（競合状態が起こりやすい） */
        current_balance = shared_resource;
        printf("Account1: checking balance = %d\n", current_balance);
        
        if
        :: current_balance >= withdrawal ->
            printf("Account1: withdrawing %d\n", withdrawal);
            shared_resource = current_balance - withdrawal;
            process1_total = process1_total + withdrawal;
            printf("Account1: new balance = %d\n", shared_resource);
        :: else ->
            printf("Account1: insufficient funds\n");
            break;
        fi
    }
}

proctype BankAccount2() {
    int j;
    int current_balance;
    int withdrawal = 15;
    
    for (j : 1 .. 4) {
        /* 非アトミックな操作 */
        current_balance = shared_resource;
        printf("Account2: checking balance = %d\n", current_balance);
        
        if
        :: current_balance >= withdrawal ->
            printf("Account2: withdrawing %d\n", withdrawal);
            shared_resource = current_balance - withdrawal;
            process2_total = process2_total + withdrawal;
            printf("Account2: new balance = %d\n", shared_resource);
        :: else ->
            printf("Account2: insufficient funds\n");
            break;
        fi
    }
}

init {
    printf("Bank account simulation with race condition\n");
    printf("Initial balance = %d\n", shared_resource);
    
    run BankAccount1();
    run BankAccount2();
    
    (_nr_pr == 1);
    
    printf("\n=== Final Results ===\n");
    printf("Remaining balance = %d\n", shared_resource);
    printf("Process1 total withdrawals = %d\n", process1_total);
    printf("Process2 total withdrawals = %d\n", process2_total);
    printf("Total withdrawn = %d\n", process1_total + process2_total);
    printf("Expected remaining = %d\n", 100 - process1_total - process2_total);
    
    /* バランスチェック（競合状態があると失敗する可能性） */
    assert(shared_resource + process1_total + process2_total == 100);
}

/* ========================================
 * 演習2: アトミック版
 * ファイル: lab1-basic-parallel/exercises/atomic_version.pml
 * ======================================== */

int shared_resource_atomic = 100;
int process1_total_atomic = 0;
int process2_total_atomic = 0;

proctype SafeBankAccount1() {
    int i;
    int withdrawal = 10;
    
    for (i : 1 .. 5) {
        atomic {
            if
            :: shared_resource_atomic >= withdrawal ->
                printf("SafeAccount1: withdrawing %d\n", withdrawal);
                shared_resource_atomic = shared_resource_atomic - withdrawal;
                process1_total_atomic = process1_total_atomic + withdrawal;
                printf("SafeAccount1: new balance = %d\n", shared_resource_atomic);
            :: else ->
                printf("SafeAccount1: insufficient funds\n");
                break;
            fi
        }
    }
}

proctype SafeBankAccount2() {
    int j;
    int withdrawal = 15;
    
    for (j : 1 .. 4) {
        atomic {
            if
            :: shared_resource_atomic >= withdrawal ->
                printf("SafeAccount2: withdrawing %d\n", withdrawal);
                shared_resource_atomic = shared_resource_atomic - withdrawal;
                process2_total_atomic = process2_total_atomic + withdrawal;
                printf("SafeAccount2: new balance = %d\n", shared_resource_atomic);
            :: else ->
                printf("SafeAccount2: insufficient funds\n");
                break;
            fi
        }
    }
}

/* アトミック版を実行するためのinit（上記のinitをコメントアウトして使用）
init {
    printf("Atomic bank account simulation\n");
    printf("Initial balance = %d\n", shared_resource_atomic);
    
    run SafeBankAccount1();
    run SafeBankAccount2();
    
    (_nr_pr == 1);
    
    printf("\n=== Final Results (Atomic) ===\n");
    printf("Remaining balance = %d\n", shared_resource_atomic);
    printf("Process1 total withdrawals = %d\n", process1_total_atomic);
    printf("Process2 total withdrawals = %d\n", process2_total_atomic);
    printf("Total withdrawn = %d\n", process1_total_atomic + process2_total_atomic);
    
    // アトミック操作では必ず成功するはず
    assert(shared_resource_atomic + process1_total_atomic + process2_total_atomic == 100);
}
*/
