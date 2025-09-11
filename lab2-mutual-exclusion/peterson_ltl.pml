/* ========================================
 * 実習2: ピーターソンアルゴリズム LTL検証版
 * ファイル: lab2-mutual-exclusion/peterson_ltl.pml
 * 
 * 目標:
 * - LTL（線形時相論理）による性質検証
 * - 相互排除、デッドロックフリー、活性の検証
 * ======================================== */

bool flag[2] = {false, false};
byte turn = 0;
byte critical_count = 0;

/* プロセスの状態を追跡するための変数 */
bool in_critical[2] = {false, false};
bool wanting[2] = {false, false};

proctype peterson_ltl(byte id) {
    byte other = 1 - id;
    
    do
    :: true ->
        /* 非クリティカルセクション */
        printf("Process %d: in non-critical section\n", id);
        
        /* エントリーを希望 */
        wanting[id] = true;
        printf("Process %d: wants to enter critical section\n", id);
        
        /* エントリーセクション */
        flag[id] = true;
        turn = other;
        
        /* 待機 */
        (flag[other] == false || turn == id);
        
        /* クリティカルセクション */
        in_critical[id] = true;
        critical_count++;
        assert(critical_count == 1);
        printf("Process %d: IN CRITICAL SECTION\n", id);
        
        /* クリティカルセクションでの作業 */
        skip;  /* 作業のプレースホルダー */
        
        critical_count--;
        in_critical[id] = false;
        printf("Process %d: leaving critical section\n", id);
        
        /* エグジットセクション */
        flag[id] = false;
        wanting[id] = false;
        
    :: break;  /* 無限ループを避けるための脱出 */
    od
}

init {
    run peterson_ltl(0);
    run peterson_ltl(1);
}

/* ========================================
 * LTL（線形時相論理）による性質定義
 * ======================================== */

/* 1. 安全性: 相互排除
 * 同時にクリティカルセクションに入ることはない */
ltl mutex { 
    [](!(in_critical[0] && in_critical[1])) 
}

/* 2. 活性: デッドロックフリー
 * 誰かがクリティカルセクションに入りたければ、
 * いつかは誰かがクリティカルセクションに入れる */
ltl deadlock_free { 
    []((wanting[0] || wanting[1]) -> <>(in_critical[0] || in_critical[1])) 
}

/* 3. 活性: 個別プロセスの活性
 * プロセス0が入りたければ、いつかは入れる */
ltl liveness_p0 { 
    [](wanting[0] -> <> in_critical[0]) 
}

/* プロセス1が入りたければ、いつかは入れる */
ltl liveness_p1 { 
    [](wanting[1] -> <> in_critical[1]) 
}

/* 4. 公平性: 飢餓回避
 * プロセスが無限に待機することはない */
ltl starvation_free_p0 { 
    []<>(wanting[0] -> <> in_critical[0]) 
}

ltl starvation_free_p1 { 
    []<>(wanting[1] -> <> in_critical[1]) 
}

/* 5. 強い公平性
 * 両方のプロセスが無限に機会を得る */
ltl strong_fairness { 
    ([]<> in_critical[0]) && ([]<> in_critical[1]) 
}

/* ========================================
 * 検証コマンド例:
 * 
 * 基本検証:
 * spin -a peterson_ltl.pml
 * gcc -o pan pan.c
 * ./pan
 * 
 * 相互排除の検証:
 * spin -a -N mutex peterson_ltl.pml
 * gcc -o pan pan.c
 * ./pan -a
 * 
 * デッドロックフリーの検証:
 * spin -a -N deadlock_free peterson_ltl.pml
 * gcc -o pan pan.c
 * ./pan -a
 * 
 * 活性の検証:
 * spin -a -N liveness_p0 peterson_ltl.pml
 * gcc -o pan pan.c
 * ./pan -a
 * ======================================== */
