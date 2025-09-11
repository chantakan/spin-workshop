/* ========================================
 * 発展例題: 食事する哲学者問題
 * ファイル: advanced-examples/philosophers.pml
 * 
 * 問題設定:
 * - 5人の哲学者が円卓に座っている
 * - 各哲学者の間に1本のフォークがある（計5本）
 * - 哲学者は考える→食べる→考える→...を繰り返す
 * - 食事には左右2本のフォークが必要
 * 
 * デッドロック条件:
 * 全員が同時に左のフォークを取ると、誰も右のフォークを取れない
 * ======================================== */

#define N 5  /* 哲学者の数 */

bool fork[N] = {true, true, true, true, true};  /* フォークの状態（true = 利用可能） */
byte eating[N] = {0, 0, 0, 0, 0};               /* 食事中の哲学者（デバッグ用） */

/* 左右のフォーク番号を計算するマクロ */
#define LEFT(i) i
#define RIGHT(i) (i + 1) % N

proctype philosopher(byte id) {
    byte meals = 0;
    byte left = LEFT(id);
    byte right = RIGHT(id);
    
    printf("Philosopher %d: started (needs forks %d and %d)\n", id, left, right);
    
    do
    :: meals < 3 ->  /* 3回食事 */
        /* 思考 */
        printf("Philosopher %d: thinking...\n", id);
        skip;
        
        printf("Philosopher %d: hungry, trying to get forks\n", id);
        
        /* 左のフォークを取る */
        printf("Philosopher %d: trying to get left fork (%d)\n", id, left);
        atomic { fork[left] == true -> fork[left] = false; }
        printf("Philosopher %d: got left fork (%d)\n", id, left);
        
        /* 右のフォークを取る */
        printf("Philosopher %d: trying to get right fork (%d)\n", id, right);
        atomic { fork[right] == true -> fork[right] = false; }
        printf("Philosopher %d: got right fork (%d)\n", id, right);
        
        /* 食事 */
        eating[id] = 1;
        printf("Philosopher %d: EATING (meal %d)\n", id, meals + 1);
        skip;  /* 食事時間 */
        eating[id] = 0;
        meals++;
        
        /* フォークを置く */
        printf("Philosopher %d: putting down forks\n", id);
        fork[left] = true;
        fork[right] = true;
        printf("Philosopher %d: released forks %d and %d\n", id, left, right);
        
    :: meals >= 3 -> break;
    od;
    
    printf("Philosopher %d: finished all meals\n", id);
}

init {
    printf("Dining Philosophers Problem (Deadlock Version)\n");
    printf("==============================================\n");
    printf("%d philosophers, %d forks\n", N, N);
    printf("Each philosopher needs 2 adjacent forks to eat\n");
    printf("WARNING: This version may deadlock!\n");
    printf("==============================================\n");
    
    byte i;
    for (i : 0 .. N-1) {
        run philosopher(i);
    }
    
    /* 全哲学者の終了を待つ（デッドロックしなければ） */
    (_nr_pr == 1);
    
    printf("\n=== All philosophers finished ===\n");
    printf("No deadlock occurred in this execution\n");
}

/* ========================================
 * 解決策1: 奇数哲学者は逆順でフォークを取る
 * ======================================== */

bool solution1_fork[N] = {true, true, true, true, true};

proctype smart_philosopher(byte id) {
    byte meals = 0;
    byte first_fork, second_fork;
    
    /* 奇数の哲学者は右→左の順序 */
    if
    :: (id % 2 == 1) ->
        first_fork = RIGHT(id);
        second_fork = LEFT(id);
        printf("SmartPhilosopher %d: will use RIGHT-LEFT order\n", id);
    :: else ->
        first_fork = LEFT(id);
        second_fork = RIGHT(id);
        printf("SmartPhilosopher %d: will use LEFT-RIGHT order\n", id);
    fi
    
    do
    :: meals < 3 ->
        printf("SmartPhilosopher %d: thinking...\n", id);
        skip;
        
        printf("SmartPhilosopher %d: hungry\n", id);
        
        /* 最初のフォーク */
        atomic { solution1_fork[first_fork] == true -> solution1_fork[first_fork] = false; }
        printf("SmartPhilosopher %d: got first fork (%d)\n", id, first_fork);
        
        /* 2番目のフォーク */
        atomic { solution1_fork[second_fork] == true -> solution1_fork[second_fork] = false; }
        printf("SmartPhilosopher %d: got second fork (%d)\n", id, second_fork);
        
        /* 食事 */
        printf("SmartPhilosopher %d: EATING (meal %d)\n", id, meals + 1);
        skip;
        meals++;
        
        /* フォークを戻す */
        solution1_fork[first_fork] = true;
        solution1_fork[second_fork] = true;
        printf("SmartPhilosopher %d: released both forks\n", id);
        
    :: meals >= 3 -> break;
    od;
    
    printf("SmartPhilosopher %d: finished\n", id);
}

/* 解決策1を実行する場合のinit
init {
    printf("Dining Philosophers - Solution 1: Asymmetric Ordering\n");
    printf("====================================================\n");
    printf("Odd philosophers take RIGHT fork first\n");
    printf("Even philosophers take LEFT fork first\n");
    printf("====================================================\n");
    
    byte i;
    for (i : 0 .. N-1) {
        run smart_philosopher(i);
    }
    
    (_nr_pr == 1);
    printf("Solution 1: All philosophers finished without deadlock!\n");
}
*/

/* ========================================
 * 解決策2: セマフォによる制限
 * 最大4人まで同時にフォークを取れる
 * ======================================== */

bool solution2_fork[N] = {true, true, true, true, true};
int room_capacity = N - 1;  /* N-1人まで同時に部屋に入れる */

proctype limited_philosopher(byte id) {
    byte meals = 0;
    
    do
    :: meals < 3 ->
        printf("LimitedPhilosopher %d: thinking...\n", id);
        skip;
        
        /* 部屋に入る許可を得る */
        printf("LimitedPhilosopher %d: requesting room access\n", id);
        atomic { room_capacity > 0 -> room_capacity--; }
        printf("LimitedPhilosopher %d: entered room (capacity: %d)\n", id, room_capacity);
        
        /* フォークを取る */
        atomic { solution2_fork[LEFT(id)] == true -> solution2_fork[LEFT(id)] = false; }
        printf("LimitedPhilosopher %d: got left fork\n", id);
        
        atomic { solution2_fork[RIGHT(id)] == true -> solution2_fork[RIGHT(id)] = false; }
        printf("LimitedPhilosopher %d: got right fork\n", id);
        
        /* 食事 */
        printf("LimitedPhilosopher %d: EATING (meal %d)\n", id, meals + 1);
        skip;
        meals++;
        
        /* フォークを戻す */
        solution2_fork[LEFT(id)] = true;
        solution2_fork[RIGHT(id)] = true;
        printf("LimitedPhilosopher %d: released forks\n", id);
        
        /* 部屋を出る */
        room_capacity++;
        printf("LimitedPhilosopher %d: left room (capacity: %d)\n", id, room_capacity);
        
    :: meals >= 3 -> break;
    od;
    
    printf("LimitedPhilosopher %d: finished\n", id);
}

/* 解決策2を実行する場合のinit
init {
    printf("Dining Philosophers - Solution 2: Limited Capacity\n");
    printf("=================================================\n");
    printf("Maximum %d philosophers can attempt to eat simultaneously\n", N-1);
    printf("=================================================\n");
    
    byte i;
    for (i : 0 .. N-1) {
        run limited_philosopher(i);
    }
    
    (_nr_pr == 1);
    printf("Solution 2: All philosophers finished without deadlock!\n");
}
*/

/* ========================================
 * 検証用LTL性質
 * ======================================== */

/* 安全性: 隣接する哲学者が同時に食事することはない */
ltl safety_adjacent { 
    [](!(eating[0] && eating[1])) &&
    [](!(eating[1] && eating[2])) &&
    [](!(eating[2] && eating[3])) &&
    [](!(eating[3] && eating[4])) &&
    [](!(eating[4] && eating[0]))
}

/* 活性: 各哲学者はいつかは食事できる */
ltl liveness_all_eat {
    <>eating[0] && <>eating[1] && <>eating[2] && <>eating[3] && <>eating[4]
}

/* 公平性: 飢餓状態の回避 */
ltl no_starvation {
    []<>eating[0] && []<>eating[1] && []<>eating[2] && []<>eating[3] && []<>eating[4]
}

/* ========================================
 * 検証コマンド例:
 * 
 * デッドロック検出:
 * spin -a philosophers.pml
 * gcc -o pan pan.c
 * ./pan -l
 * 
 * LTL検証:
 * spin -a -N safety_adjacent philosophers.pml
 * gcc -o pan pan.c
 * ./pan -a
 * 
 * 統計比較:
 * ./pan -n  # 状態数を比較
 * ======================================== */
