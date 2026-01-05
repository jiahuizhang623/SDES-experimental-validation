%% 完整系统：G与G'的Parallel Composition + 验证器构造
clear all; close all; clc;

fprintf('===============================================\n');
fprintf('  系统G与G''的Parallel Composition\n');
fprintf('  验证器V_G标准构造算法\n');
fprintf('===============================================\n\n');

%% 第一步：定义原始系统G
fprintf('=== 第一步：定义系统G ===\n');
G = define_system_G();

%% 第二步：定义系统G'
fprintf('\n=== 第二步：定义系统G'' ===\n');
G_prime = define_system_G_prime();

%% 第三步：计算G || G'
fprintf('\n=== 第三步：计算 G || G'' ===\n');
tic;
G_T = parallel_composition_G_Gprime_corrected(G, G_prime);
parallel_time = toc;

fprintf('Parallel Composition 计算完成！\n');
fprintf('时间: %.4f 秒\n', parallel_time);
fprintf('G_T = G || G'' 有 %d 个状态，%d 个转移\n', ...
    length(G_T.X), length(G_T.delta_keys));

%% 第四步：构造验证器V_{G_T}（10分钟超时）
fprintf('\n=== 第四步：构造验证器V_{G_T}（10分钟超时） ===\n');
[V_G_T, construction_time, timed_out] = construct_verifier_corrected(G_T, 600);

%% 第五步：显示详细结果
fprintf('\n===============================================\n');
fprintf('                   结果汇总\n');
fprintf('===============================================\n\n');

fprintf('原始系统 G:\n');
fprintf('  状态数: %d\n', length(G.X));
fprintf('  事件数: %d\n', length(G.Sigma));
fprintf('  可观事件: %s\n', strjoin(G.Sigma_o, ', '));
fprintf('  不可观事件: %s\n', strjoin(G.Sigma_uo, ', '));
fprintf('  秘密状态: %d\n', G.S);

fprintf('\n系统 G'':\n');
fprintf('  状态数: %d\n', length(G_prime.X));
fprintf('  事件数: %d\n', length(G_prime.Sigma));
fprintf('  可观事件: %s\n', strjoin(G_prime.Sigma_o, ', '));
fprintf('  不可观事件: %s\n', strjoin(G_prime.Sigma_uo, ', '));
fprintf('  秘密状态: %d\n', G_prime.S);

fprintf('\nParallel Composition 结果 G_T = G || G'':\n');
fprintf('  状态数: %d\n', length(G_T.X));

% 可达性分析
%fprintf('\n可达性分析：\n');
%reachable_states = analyze_reachability_detailed(G_T);
%fprintf('  从初始状态可达的状态数: %d/%d\n', ...
%    length(reachable_states), length(G_T.X));

fprintf('\n验证器 V_{G_T} 构造:\n');
if V_G_T.timed_out
    fprintf('  ? 构造超时\n');
else
    fprintf('  ? 构造完成\n');
end
fprintf('  构造时间: %.4f 秒\n', V_G_T.construction_time);
fprintf('  验证器状态数: %d\n', V_G_T.state_count);
fprintf('  验证器转移数: %d\n', V_G_T.transition_count);
fprintf('  总迭代次数: %d\n', V_G_T.iterations);

% 保存结果
save('verifier_results_G_Gprime.mat', 'G', 'G_prime', 'G_T', 'V_G_T');

fprintf('\n===============================================\n');
fprintf('           程序执行完毕\n');
fprintf('===============================================\n');

% ==================== 以下是所有函数定义 ====================

%% 定义系统G
function G = define_system_G()
    G = struct();
    
    % 状态集合
    G.X = [0, 1, 2, 3, 4];
    
    % 事件集合
    G.Sigma = {'a', 'b', 'c', 'u'};
    G.Sigma_o = {'a', 'b', 'c'};  % 可观事件
    G.Sigma_uo = {'u'};           % 不可观事件
    
    % 初始状态和秘密状态
    G.x0 = 0;
    G.S = 3;  % 状态3是秘密状态
    
    % 转移函数
    G.delta = containers.Map();
    
    % 状态0的转移
    G.delta('0_a') = 2;
    G.delta('0_u') = 1;
    
    % 状态1的转移
    G.delta('1_a') = 3;
    
    % 状态2的转移
    G.delta('2_a') = 4;
    G.delta('2_c') = 1;
    
    % 状态3的转移
    G.delta('3_a') = 4;
    G.delta('3_b') = 2;
    
    % 状态4的转移
    G.delta('4_a') = 4;
    
    % 获取所有转移键
    G.delta_keys = keys(G.delta);
    
    fprintf('系统G定义完成：\n');
    fprintf('  状态: 0,1,2,3,4\n');
    fprintf('  事件: a,b,c,u\n');
    fprintf('  秘密状态: 3\n');
end

%% 定义系统G'
function G_prime = define_system_G_prime()
    G_prime = struct();
    
    % 状态集合 - 使用不同的编号：100,101,102,103,104 表示 0',1',2',3',4'
    G_prime.X = [100, 101, 102, 103, 104];  % 0',1',2',3',4'
    
    % 事件集合
    G_prime.Sigma = {'a''', 'b''', 'c''', 'u'''};
    G_prime.Sigma_o = {'a''', 'b''', 'c'''};  % 可观事件
    G_prime.Sigma_uo = {'u'''};               % 不可观事件
    
    % 初始状态和秘密状态
    G_prime.x0 = 100;  % 0'
    G_prime.S = 103;   % 3' 是秘密状态
    
    % 转移函数
    G_prime.delta = containers.Map();
    
    % 状态0' (100) 的转移
    G_prime.delta('100_a''') = 102;  % a': 0'→2'
    G_prime.delta('100_u''') = 101;  % u': 0'→1'
    
    % 状态1' (101) 的转移
    G_prime.delta('101_a''') = 103;  % a': 1'→3'
    
    % 状态2' (102) 的转移
    G_prime.delta('102_a''') = 104;  % a': 2'→4'
    G_prime.delta('102_c''') = 101;  % c': 2'→1'
    
    % 状态3' (103) 的转移
    G_prime.delta('103_a''') = 104;  % a': 3'→4'
    G_prime.delta('103_b''') = 102;  % b': 3'→2'
    
    % 状态4' (104) 的转移
    G_prime.delta('104_a''') = 104;  % a': 4'→4'
    
    % 获取所有转移键
    G_prime.delta_keys = keys(G_prime.delta);
    
    fprintf('系统G''定义完成：\n');
    fprintf('  状态: 0''(100),1''(101),2''(102),3''(103),4''(104)\n');
    fprintf('  事件: a'',b'',c'',u''\n');
    fprintf('  秘密状态: 3''(103)\n');
end

%% G与G'的Parallel Composition
function G_T = parallel_composition_G_Gprime_corrected(G, G_prime)
    fprintf('计算 G || G'' (系统G与G''的Parallel Composition)...\n');
    
    % 初始化结果系统
    G_T = struct();
    
    % 状态集合：G × G' 
    fprintf('计算状态集合...\n');
    G_T.X = [];
    state_map = containers.Map();  % (x,x') -> 新编号
    state_pairs = {};              % 新编号 -> (x,x')
    reverse_state_map = containers.Map(); % 新编号 -> 原始状态对字符串
    
    state_counter = 0;
    for x = G.X
        for x_prime = G_prime.X
            % 创建复合状态
            state_str = sprintf('(%d,%d)', x, x_prime);
            state_map(state_str) = state_counter;
            state_pairs{state_counter+1} = [x, x_prime];
            reverse_state_map(num2str(state_counter)) = state_str;
            G_T.X = [G_T.X, state_counter];
            state_counter = state_counter + 1;
        end
    end
    
    fprintf('  G有 %d 个状态: 0,1,2,3,4\n', length(G.X));
    fprintf('  G''有 %d 个状态: 0'',1'',2'',3'',4''\n', length(G_prime.X));
    fprintf('  G × G''有 %d 个复合状态\n', length(G_T.X));
    
    % 存储映射信息
    G_T.state_pairs = state_pairs;
    G_T.state_map = state_map;
    G_T.reverse_state_map = reverse_state_map;
    
    % 事件集合：G和G'事件的并集
    G_T.Sigma = unique([G.Sigma, G_prime.Sigma]);
    
    % 区分事件类型
    G_T.Sigma_o = unique([G.Sigma_o, G_prime.Sigma_o]);
    G_T.Sigma_uo = unique([G.Sigma_uo, G_prime.Sigma_uo]);
    
    fprintf('  事件总数: %d\n', length(G_T.Sigma));
    fprintf('  可观事件: %s\n', strjoin(G_T.Sigma_o, ', '));
    fprintf('  不可观事件: %s\n', strjoin(G_T.Sigma_uo, ', '));
    
    % 初始状态
    initial_str = sprintf('(%d,%d)', G.x0, G_prime.x0);
    G_T.x0 = state_map(initial_str);
    
    fprintf('  初始状态: %d %s\n', G_T.x0, initial_str);
    
    % 显示前几个状态映射
    fprintf('\n  状态映射示例（前10个）:\n');
    for i = 0:min(9, length(G_T.X)-1)
        state_str = reverse_state_map(num2str(i));
        fprintf('    状态 %d = %s\n', i, state_str);
    end
    
    % 计算G_T的转移函数
    fprintf('\n  计算G_T的转移函数...\n');
    G_T.delta = containers.Map();
    transfer_count = 0;
    
    % 为G_T的每个状态计算转移
    for i = 1:length(G_T.X)
        state_num = G_T.X(i);
        state_pair = state_pairs{state_num+1};
        x = state_pair(1);      % G的状态
        x_prime = state_pair(2); % G'的状态
        
        % 处理G的事件（私有事件）
        for j = 1:length(G.Sigma)
            sigma = G.Sigma{j};
            key_g = sprintf('%d_%s', x, sigma);
            
            if isKey(G.delta, key_g)
                next_x = G.delta(key_g);
                % G'状态不变
                next_str = sprintf('(%d,%d)', next_x, x_prime);
                
                if isKey(state_map, next_str)
                    next_state = state_map(next_str);
                    delta_key = sprintf('%d_%s', state_num, sigma);
                    G_T.delta(delta_key) = next_state;
                    transfer_count = transfer_count + 1;
                end
            end
        end
        
        % 处理G'的事件（私有事件）
        for j = 1:length(G_prime.Sigma)
            sigma = G_prime.Sigma{j};
            key_gprime = sprintf('%d_%s', x_prime, sigma);
            
            if isKey(G_prime.delta, key_gprime)
                next_x_prime = G_prime.delta(key_gprime);
                % G状态不变
                next_str = sprintf('(%d,%d)', x, next_x_prime);
                
                if isKey(state_map, next_str)
                    next_state = state_map(next_str);
                    delta_key = sprintf('%d_%s', state_num, sigma);
                    G_T.delta(delta_key) = next_state;
                    transfer_count = transfer_count + 1;
                end
            end
        end
    end
    
    G_T.delta_keys = keys(G_T.delta);
    
    fprintf('\nParallel Composition 完成！\n');
    fprintf('  G_T状态数: %d\n', length(G_T.X));
    fprintf('  G_T事件数: %d\n', length(G_T.Sigma));
    fprintf('  G_T转移数: %d\n', transfer_count);
    
    % 可达性分析
    fprintf('\n=== 详细可达性分析 ===\n');
    [reachable, reachable_info] = analyze_reachability_complete(G_T);
    fprintf('  从初始状态可达的状态数: %d/%d\n', length(reachable), length(G_T.X));
    
    if length(reachable) < length(G_T.X)
        unreachable = setdiff(G_T.X, reachable);
        fprintf('  不可达的状态数: %d\n', length(unreachable));
        
        % 分析为什么不可达
        fprintf('\n  不可达状态分析（前5个）:\n');
        for k = 1:min(5, length(unreachable))
            state_num = unreachable(k);
            state_str = reverse_state_map(num2str(state_num));
            state_pair = state_pairs{state_num+1};
            fprintf('    状态 %d = %s (G:%d, G'':%d)\n', ...
                state_num, state_str, state_pair(1), state_pair(2));
            
            % 检查入度
            in_degree = 0;
            for s = G_T.X
                for sigma = G_T.Sigma
                    key = sprintf('%d_%s', s, sigma{1});
                    if isKey(G_T.delta, key) && G_T.delta(key) == state_num
                        in_degree = in_degree + 1;
                    end
                end
            end
            fprintf('      入度: %d\n', in_degree);
        end
    else
        fprintf('  ? 所有状态都可达！\n');
    end
    
    % 显示转移密度
    fprintf('\n  转移密度分析:\n');
    out_degrees = zeros(1, length(G_T.X));
    for i = 1:length(G_T.X)
        state_num = G_T.X(i);
        degree = 0;
        for sigma = G_T.Sigma
            key = sprintf('%d_%s', state_num, sigma{1});
            if isKey(G_T.delta, key)
                degree = degree + 1;
            end
        end
        out_degrees(i) = degree;
    end
    
    fprintf('    平均出度: %.2f\n', mean(out_degrees));
    fprintf('    最大出度: %d\n', max(out_degrees));
    fprintf('    最小出度: %d\n', min(out_degrees));
    fprintf('    出度为0的状态数: %d\n', sum(out_degrees == 0));
    
    % 显示从初始状态出发的路径
    fprintf('\n  从初始状态 %d %s 出发的转移:\n', G_T.x0, initial_str);
    display_transitions_from_state(G_T, G_T.x0, 5);
end

%% 可达性分析函数
function [reachable, info] = analyze_reachability_complete(G)
    reachable = [G.x0];
    queue = [G.x0];
    visited = false(1, max(G.X)+1);
    if G.x0 <= max(G.X)
        visited(G.x0+1) = true;
    end
    
    depth = containers.Map();
    depth(num2str(G.x0)) = 0;
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        current_depth = depth(num2str(current));
        
        for sigma = G.Sigma
            key = sprintf('%d_%s', current, sigma{1});
            if isKey(G.delta, key)
                next_state = G.delta(key);
                if next_state <= max(G.X) && ~visited(next_state+1)
                    visited(next_state+1) = true;
                    reachable = [reachable, next_state];
                    queue = [queue, next_state];
                    depth(num2str(next_state)) = current_depth + 1;
                end
            end
        end
    end
    
    reachable = unique(reachable);
    
    % 收集深度信息
    depths = [];
    for i = 1:length(reachable)
        depths = [depths, depth(num2str(reachable(i)))];
    end
    
    info = struct();
    info.reachable = reachable;
    info.depths = depths;
    info.max_depth = max(depths);
    info.avg_depth = mean(depths);
end

%% 显示从某个状态出发的转移
function display_transitions_from_state(G, state_num, max_display)
    count = 0;
    for sigma = G.Sigma
        key = sprintf('%d_%s', state_num, sigma{1});
        if isKey(G.delta, key)
            next_state = G.delta(key);
            
            % 获取状态对信息
            if isfield(G, 'state_pairs')
                state_pair = G.state_pairs{state_num+1};
                next_pair = G.state_pairs{next_state+1};
                fprintf('    %s: (%d,%d) → (%d,%d)\n', ...
                    sigma{1}, state_pair(1), state_pair(2), ...
                    next_pair(1), next_pair(2));
            else
                fprintf('    %s: %d → %d\n', sigma{1}, state_num, next_state);
            end
            
            count = count + 1;
            if count >= max_display
                fprintf('    ...\n');
                break;
            end
        end
    end
    
    if count == 0
        fprintf('    无转移（死锁状态）\n');
    end
end


%% 验证器构造算法
function [V_G, construction_time, timed_out] = construct_verifier_corrected(G, timeout_seconds)
    fprintf('开始构造验证器...\n');
    
    total_start_time = tic;  % 总计时开始
    timed_out = false;
    
    % 初始化验证器结构
    V_G = struct();
    V_G.Q = {};
    V_G.f = containers.Map();
    V_G.full_states = {};
    
    % 阶段1：计算初始状态的时间应该计入
    fprintf('\n=== 阶段1：计算初始状态 ===\n');
    stage1_start = tic;
    x0 = G.x0;
    r0 = UR([x0], G.delta, G.Sigma_uo, G.X);
    odot_r0 = odot_operator(r0, G.delta, G.Sigma_uo, G.X);
    R0 = {odot_r0};
    q0 = {x0, r0, R0};
    stage1_time = toc(stage1_start);
    
    fprintf('初始状态计算完成，耗时 %.4f 秒\n', stage1_time);
    fprintf('q0 = (%d, %s, %s)\n', x0, setToString(r0), relationSetToString(R0));
    
    V_G.Q{1} = q0;
    V_G.full_states{1} = stateToStringFull(q0);
    
    % 预估状态空间
    fprintf('\n=== 状态空间预估 ===\n');
    fprintf('|X| = %d\n', length(G.X));
    fprintf('|Σ| = %d\n', length(G.Sigma));
    fprintf('|Σ_o| = %d, |Σ_uo| = %d\n', length(G.Sigma_o), length(G.Sigma_uo));
    
    % 计算理论状态数上限
    max_possible_r = 2^length(G.X);  % r ∈ 2^X
    % R ∈ 2^{2^{X×X}}，但实际会更小
    fprintf('理论状态数上限: |Q| ≤ |X| × 2^{|X|} × 2^{2^{|X|×|X|}}\n');
    fprintf('              ≤ %d × 2^{%d} × 2^{2^{%d}}\n', ...
        length(G.X), length(G.X), length(G.X)*length(G.X));
    
    % 阶段2：状态空间探索
    fprintf('\n=== 阶段2：状态空间探索（开始） ===\n');
    stage2_start = tic;
    
    queue = {q0};
    visited = containers.Map();
    visited(stateToString(q0)) = true;
    
    state_count = 1;
    transition_count = 0;
    iteration = 0;
    max_R_size = length(R0);
    
    % 记录时间消耗
    time_UR = 0;
    time_odot = 0;
    time_Xi = 0;
    time_compose = 0;
    time_other = 0;
    
    % 在构造函数中时间计算：
while ~isempty(queue)
    % 检查总超时
    total_elapsed = toc(total_start_time);
    if total_elapsed > timeout_seconds
        fprintf('\n? 构造超时！总时间 %.1f 秒 > %d 秒\n', ...
            total_elapsed, timeout_seconds);
        timed_out = true;
        break;
    end
    
    iteration = iteration + 1;
    current_q = queue{1};
    queue(1) = [];
    
    [x, r, R] = deal(current_q{:});
    
    % 显示进度
    if mod(iteration, 1) == 0
        total_elapsed = toc(total_start_time);
        fprintf('迭代 %4d: 状态 %4d, 队列 %4d, 总时间 %.3fs\n', ...
            iteration, state_count, length(queue), total_elapsed);
        fprintf('        当前: x=%2d, |r|=%2d, |R|=%2d\n', ...
            x, length(r), length(R));
    end
    
    % 处理所有事件
    for i = 1:length(G.Sigma)
        sigma = G.Sigma{i};
        key = sprintf('%d_%s', x, sigma);
        
        if isKey(G.delta, key)
            % 重置本次迭代的计时
            iter_UR_time = 0;
            iter_odot_time = 0;
            iter_Xi_time = 0;
            iter_compose_time = 0;
            
            % 开始本次转移的总计时
            transfer_start = tic;
            
            next_x = G.delta(key);
            
            if ismember(sigma, G.Sigma_uo)
                % 不可观事件
                next_r = r;
                next_R = R;
            else
                % 可观事件
                
                % 计算 Next_σ(r)
                next_sigma_set = Next_sigma(r, sigma, G.delta);
                
                % 计算 r' = UR(Next_σ(r))
                UR_start = tic;
                next_r = UR(next_sigma_set, G.delta, G.Sigma_uo, G.X);
                iter_UR_time = toc(UR_start);
                time_UR = time_UR + iter_UR_time;
                
                % 计算 Ξ(σ)
                Xi_start = tic;
                Xi_sigma = compute_Xi(sigma, G.delta, G.Sigma_uo, G.X);
                iter_Xi_time = toc(Xi_start);
                time_Xi = time_Xi + iter_Xi_time;
                
                % 计算 R' = {ρ ? Ξ(σ) : ρ ∈ R} ∪ {⊙(r')}
                R_prime = {};
                
                % 第一部分：{ρ ? Ξ(σ) : ρ ∈ R}
                for j = 1:length(R)
                    rho = R{j};
                    compose_start = tic;
                    composition = compose_relations(rho, Xi_sigma);
                    iter_compose_time = iter_compose_time + toc(compose_start);
                    
                    if ~is_relation_empty(composition)
                        R_prime = add_relation_to_set(R_prime, composition);
                    end
                end
                time_compose = time_compose + iter_compose_time;
                
                % 第二部分：{⊙(r')}
                odot_start = tic;
                odot_r_prime = odot_operator(next_r, G.delta, G.Sigma_uo, G.X);
                iter_odot_time = toc(odot_start);
                time_odot = time_odot + iter_odot_time;
                
                if ~is_relation_empty(odot_r_prime)
                    R_prime = add_relation_to_set(R_prime, odot_r_prime);
                end
                
                next_R = R_prime;
            end
            
            next_q = {next_x, next_r, next_R};
            
            % 记录转移
            from_key = stateToString(current_q);
            to_key = stateToString(next_q);
            transition_key = sprintf('f(%s, %s)', from_key, sigma);
            
            if ~isKey(V_G.f, transition_key)
                V_G.f(transition_key) = next_q;
                transition_count = transition_count + 1;
            end
            
            % 如果新状态未被访问，加入队列
            if ~isKey(visited, to_key)
                visited(to_key) = true;
                state_count = state_count + 1;
                V_G.Q{state_count} = next_q;
                V_G.full_states{state_count} = stateToStringFull(next_q);
                queue{end+1} = next_q;
                
                if length(next_R) > max_R_size
                    max_R_size = length(next_R);
                    fprintf('  ! 最大R集合更新: %d\n', max_R_size);
                end
            end
            
            % 计算本次转移的总时间
            transfer_total_time = toc(transfer_start);
            
            % 计算其他操作时间（不重复计算已经计时的部分）
            other_time = transfer_total_time - (iter_UR_time + iter_odot_time + ...
                iter_Xi_time + iter_compose_time);
            time_other = time_other + max(0, other_time); 
        end
    end
end
    
    stage2_time = toc(stage2_start);
    
    % 计算总构造时间
    construction_time = stage1_time + stage2_time;
    
    % 保存详细时间统计
    V_G.time_stats = struct(...
        'stage1_initial', stage1_time, ...
        'stage2_exploration', stage2_time, ...
        'total', construction_time, ...
        'time_UR', time_UR, ...
        'time_odot', time_odot, ...
        'time_Xi', time_Xi, ...
        'time_compose', time_compose, ...
        'time_other', time_other);
    
    % 保存统计信息
    V_G.construction_time = construction_time;
    V_G.timed_out = timed_out;
    V_G.state_count = state_count;
    V_G.transition_count = transition_count;
    V_G.iterations = iteration;
    V_G.max_R_size = max_R_size;
    V_G.f_keys = keys(V_G.f);
    
    % 将完整状态存储到工作区
    assignin('base', 'V_G_T_complete', V_G);
    assignin('base', 'V_G_T_full_states', V_G.full_states);
    assignin('base', 'V_G_T_Q', V_G.Q);
    assignin('base', 'V_G_T_f', V_G.f);
    
    fprintf('\n=== 构造结束 ===\n');
    if timed_out
        fprintf('? 超时终止\n');
    else
        fprintf('? 正常完成\n');
    end
    
    fprintf('\n时间统计：\n');
    fprintf('  阶段1（初始状态）: %.4f 秒\n', stage1_time);
    fprintf('  阶段2（状态探索）: %.4f 秒\n', stage2_time);
    fprintf('  总构造时间: %.4f 秒\n', construction_time);
    
    
    fprintf('\n状态统计：\n');
    fprintf('  总状态数: %d\n', state_count);
    fprintf('  总转移数: %d\n', transition_count);
    fprintf('  总迭代次数: %d\n', iteration);
    
    % 分析状态空间
    if ~timed_out && state_count < 1000
        fprintf('\n?? 警告：构造的状态数较少\n');
        fprintf('  可能原因分析：\n');
        
        % 分析G_T的结构
        fprintf('  G_T信息：\n');
        fprintf('    状态数: %d\n', length(G.X));
        fprintf('    转移数: %d\n', length(G.delta_keys));
        fprintf('    从初始状态出发的转移：\n');
        
        initial_transitions = 0;
        for sigma = G.Sigma
            key = sprintf('%d_%s', G.x0, sigma{1});
            if isKey(G.delta, key)
                fprintf('      %s -> %d\n', sigma{1}, G.delta(key));
                initial_transitions = initial_transitions + 1;
            end
        end
        fprintf('    共 %d 个转移\n', initial_transitions);
        
        % 分析可达状态
        fprintf('\n  G_T的可达性分析：\n');
        reachable_states = get_reachable_states(G);
        fprintf('    从初始状态可达的状态数: %d/%d\n', ...
            length(reachable_states), length(G.X));
    end
end

% 辅助函数：获取G中从初始状态可达的状态
function reachable = get_reachable_states(G)
    reachable = [G.x0];
    queue = [G.x0];
    visited = false(1, max(G.X)+1);
    visited(G.x0+1) = true;
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        
        for sigma = G.Sigma
            key = sprintf('%d_%s', current, sigma{1});
            if isKey(G.delta, key)
                next_state = G.delta(key);
                if ~visited(next_state+1)
                    visited(next_state+1) = true;
                    reachable = [reachable, next_state];
                    queue = [queue, next_state];
                end
            end
        end
    end
    reachable = unique(reachable);
end

% UR函数：不可观可达
function r_set = UR(r, delta, Sigma_uo, X)
    if isempty(r)
        r_set = [];
        return;
    end
    
    r_set = r(:)';  % 确保是行向量
    queue = r_set;
    visited = false(1, max(X)+1);
    
    for i = 1:length(queue)
        if queue(i) <= max(X)
            visited(queue(i)+1) = true;
        end
    end
    
    while ~isempty(queue)
        current_state = queue(1);
        queue(1) = [];
        
        for i = 1:length(Sigma_uo)
            sigma = Sigma_uo{i};
            key = sprintf('%d_%s', current_state, sigma);
            
            if isKey(delta, key)
                next_state = delta(key);
                
                if next_state <= max(X) && ~visited(next_state+1)
                    visited(next_state+1) = true;
                    r_set = [r_set, next_state];
                    queue = [queue, next_state];
                end
            end
        end
    end
    r_set = unique(r_set);
end

% Next_sigma函数：可观转移
function next_set = Next_sigma(r, sigma, delta)
    next_set = [];
    
    for i = 1:length(r)
        state = r(i);
        key = sprintf('%d_%s', state, sigma);
        
        if isKey(delta, key)
            next_state = delta(key);
            next_set = [next_set, next_state];
        end
    end
    next_set = unique(next_set);
end

% Ξ(σ)函数：计算观察σ后可能的状态对
function Xi_set = compute_Xi(sigma, delta, Sigma_uo, X)
    Xi_set = {};
    
    for start_state = X
        % 情况1：直接通过σ转移
        key_direct = sprintf('%d_%s', start_state, sigma);
        if isKey(delta, key_direct)
            next_state = delta(key_direct);
            Xi_set{end+1} = [start_state, next_state];
        end
        
        % 情况2：通过不可观事件后再通过σ转移
        % 首先计算从start_state不可观可达的所有状态
        ur_start = UR([start_state], delta, Sigma_uo, X);
        
        for intermediate_state = ur_start
            key_indirect = sprintf('%d_%s', intermediate_state, sigma);
            if isKey(delta, key_indirect)
                next_state = delta(key_indirect);
                pair = [start_state, next_state];
                
                % 检查是否已存在
                found = false;
                for k = 1:length(Xi_set)
                    if isequal(Xi_set{k}, pair)
                        found = true;
                        break;
                    end
                end
                if ~found
                    Xi_set{end+1} = pair;
                end
            end
        end
    end
    
    % 确保没有重复
    Xi_set = simplify_relation(Xi_set);
end

% 关系复合运算：ρ1 ? ρ2
function composition = compose_relations(rho1, rho2)
    composition = {};
    
    if isempty(rho1) || isempty(rho2)
        return;
    end
    
    for i = 1:length(rho1)
        pair1 = rho1{i};
        x1 = pair1(1);
        x2 = pair1(2);
        
        for j = 1:length(rho2)
            pair2 = rho2{j};
            if pair2(1) == x2
                new_pair = [x1, pair2(2)];
                
                % 检查是否已存在
                found = false;
                for k = 1:length(composition)
                    if isequal(composition{k}, new_pair)
                        found = true;
                        break;
                    end
                end
                if ~found
                    composition{end+1} = new_pair;
                end
            end
        end
    end
    
    composition = simplify_relation(composition);
end

% ⊙运算符：⊙(r) = {(x, x') ∈ r × X : ? s ∈ Σ_uo^* s.t. δ(x, s) = x'}
function odot_set = odot_operator(r, delta, Sigma_uo, X)
    odot_set = {};
    
    if isempty(r)
        return;
    end
    
    for i = 1:length(r)
        state1 = r(i);
        
        % 计算从state1不可观可达的所有状态
        reachable = UR([state1], delta, Sigma_uo, X);
        
        for j = 1:length(reachable)
            state2 = reachable(j);
            odot_set{end+1} = [state1, state2];
        end
    end
    
    odot_set = simplify_relation(odot_set);
end

% 简化关系：去除重复对
function simplified = simplify_relation(relation)
    if isempty(relation)
        simplified = {};
        return;
    end
    
    pairs_matrix = [];
    for i = 1:length(relation)
        pairs_matrix = [pairs_matrix; relation{i}];
    end
    
    if isempty(pairs_matrix)
        simplified = {};
        return;
    end
    
    pairs_matrix = unique(pairs_matrix, 'rows', 'stable');
    
    simplified = {};
    for i = 1:size(pairs_matrix, 1)
        simplified{end+1} = pairs_matrix(i, :);
    end
end

% 检查关系是否为空
function result = is_relation_empty(relation)
    result = isempty(relation) || (iscell(relation) && length(relation) == 0);
end

% 添加关系到集合（去重）
function new_set = add_relation_to_set(R_set, new_relation)
    new_set = R_set;
    
    if isempty(new_relation)
        return;
    end
    
    found = false;
    for i = 1:length(R_set)
        if are_relations_equal(R_set{i}, new_relation)
            found = true;
            break;
        end
    end
    
    if ~found
        new_set{end+1} = new_relation;
    end
end

% 检查两个关系是否相等
function equal = are_relations_equal(rel1, rel2)
    if length(rel1) ~= length(rel2)
        equal = false;
        return;
    end
    
    if isempty(rel1) && isempty(rel2)
        equal = true;
        return;
    end
    
    mat1 = [];
    for i = 1:length(rel1)
        mat1 = [mat1; rel1{i}];
    end
    mat1 = sortrows(mat1);
    
    mat2 = [];
    for i = 1:length(rel2)
        mat2 = [mat2; rel2{i}];
    end
    mat2 = sortrows(mat2);
    
    equal = isequal(mat1, mat2);
end

% 状态转字符串（用于键值）
function str = stateToString(q)
    if length(q) == 3
        x = q{1};
        r = q{2};
        R = q{3};
        
        % 排序r
        r_sorted = sort(r);
        r_str = '{';
        for i = 1:length(r_sorted)
            r_str = [r_str, num2str(r_sorted(i))];
            if i < length(r_sorted)
                r_str = [r_str, ','];
            end
        end
        r_str = [r_str, '}'];
        
        % R的完整表示（不简化！）
        if is_relation_empty(R)  % 使用修正后的函数名
            R_str = '{}';
        else
            R_str = '{';
            for i = 1:length(R)
                rho = R{i};
                if is_relation_empty(rho)
                    rho_str = '?';
                else
                    rho_str = '{';
                    for j = 1:length(rho)
                        pair = rho{j};
                        rho_str = [rho_str, sprintf('(%d,%d)', pair(1), pair(2))];
                        if j < length(rho)
                            rho_str = [rho_str, ','];
                        end
                    end
                    rho_str = [rho_str, '}'];
                end
                R_str = [R_str, rho_str];
                if i < length(R)
                    R_str = [R_str, ','];
                end
            end
            R_str = [R_str, '}'];
        end
        
        str = sprintf('(%d,%s,%s)', x, r_str, R_str);
    else
        str = 'Invalid state';
    end
end

% 详细的状态字符串表示
function str = stateToStringDetailed(q)
    if length(q) == 3
        x = q{1};
        r = q{2};
        R = q{3};
        
        % 排序r
        r_sorted = sort(r);
        r_str = '{';
        for i = 1:length(r_sorted)
            r_str = [r_str, num2str(r_sorted(i))];
            if i < length(r_sorted)
                r_str = [r_str, ','];
            end
        end
        r_str = [r_str, '}'];
        
        % 详细表示R
        if isempty(R)
            R_str = '{}';
        else
            R_str = '{';
            for i = 1:length(R)
                rho = R{i};
                R_str = [R_str, relationToString(rho)];
                if i < length(R)
                    R_str = [R_str, ', '];
                end
            end
            R_str = [R_str, '}'];
        end
        
        str = sprintf('(%d, %s, %s)', x, r_str, R_str);
    else
        str = 'Invalid state';
    end
end

function str = stateToStringFull(q)
    % 生成完整的、无简化的状态字符串表示
    if length(q) == 3
        x = q{1};
        r = q{2};
        R = q{3};
        
        % 排序r
        r_sorted = sort(r);
        r_str = '{';
        for i = 1:length(r_sorted)
            r_str = [r_str, num2str(r_sorted(i))];
            if i < length(r_sorted)
                r_str = [r_str, ','];
            end
        end
        r_str = [r_str, '}'];
        
        % R的完整表示
        R_str = '{';
        for i = 1:length(R)
            rho = R{i};
            if is_relation_empty(rho)
                rho_str = '?';
            else
                % 对关系中的对排序以确保一致性
                pairs = [];
                for j = 1:length(rho)
                    pairs = [pairs; rho{j}];
                end
                pairs = sortrows(pairs);
                
                rho_str = '{';
                for j = 1:size(pairs, 1)
                    rho_str = [rho_str, sprintf('(%d,%d)', pairs(j,1), pairs(j,2))];
                    if j < size(pairs, 1)
                        rho_str = [rho_str, ','];
                    end
                end
                rho_str = [rho_str, '}'];
            end
            
            R_str = [R_str, rho_str];
            if i < length(R)
                R_str = [R_str, ','];
            end
        end
        R_str = [R_str, '}'];
        
        str = sprintf('(%d, %s, %s)', x, r_str, R_str);
    else
        str = 'Invalid state';
    end
end

% 集合转字符串
function str = setToString(s)
    if isempty(s)
        str = '?';
        return;
    end
    
    s_sorted = sort(s);
    str = '{';
    for i = 1:length(s_sorted)
        str = [str, num2str(s_sorted(i))];
        if i < length(s_sorted)
            str = [str, ','];
        end
    end
    str = [str, '}'];
end

% 关系转字符串
function str = relationToString(rho)
    if isempty(rho)
        str = '?';
        return;
    end
    
    str = '{';
    for i = 1:length(rho)
        pair = rho{i};
        str = [str, sprintf('(%d,%d)', pair(1), pair(2))];
        if i < length(rho)
            str = [str, ','];
        end
    end
    str = [str, '}'];
end

% 关系集合转字符串
function str = relationSetToString(R)
    if isempty(R)
        str = '{}';
        return;
    end
    
    str = '{';
    for i = 1:length(R)
        rho = R{i};
        str = [str, relationToString(rho)];
        if i < length(R)
            str = [str, ','];
        end
    end
    str = [str, '}'];
end

% 验证
function verify_formulas(V_G, G)
    fprintf('验证：\n');
    
    % 验证初始状态公式
    q0 = V_G.Q{1};
    [x0, r0, R0] = deal(q0{:});
    
    fprintf('1. 初始状态 q0 = (x0, r0, R0):\n');
    fprintf('   x0 = %d (正确)\n', G.x0);
    
    % 验证 r0 = UR({x0})
    expected_r0 = UR([G.x0], G.delta, G.Sigma_uo, G.X);
    if isequal(sort(r0), sort(expected_r0))
        fprintf('   r0 = UR({x0}) = %s (正确)\n', setToString(r0));
    else
        fprintf('   r0 = %s，但 UR({x0}) = %s (错误!)\n', ...
            setToString(r0), setToString(expected_r0));
    end
    
    % 验证 R0 = {⊙(r0)}
    expected_odot_r0 = odot_operator(r0, G.delta, G.Sigma_uo, G.X);
    if length(R0) == 1 && are_relations_equal(R0{1}, expected_odot_r0)
        fprintf('   R0 = {⊙(r0)} (正确)\n');
    else
        fprintf('   R0 计算错误\n');
    end
    
    % 验证转移公式
    fprintf('\n2. 转移函数验证：\n');
    f_keys = keys(V_G.f);
    for i = 1:min(5, length(f_keys))  % 只检查前5个转移
        key = f_keys{i};
        % 解析键值
        tokens = strsplit(key(3:end-1), ', ');
        from_state_str = tokens{1};
        event = tokens{2}(2:end-1);
        
        % 找到对应的源状态
        for j = 1:length(V_G.Q)
            if strcmp(stateToString(V_G.Q{j}), from_state_str)
                q = V_G.Q{j};
                break;
            end
        end
        
        [x, r, R] = deal(q{:});
        
        % 验证转移是否在G中定义
        key_g = sprintf('%d_%s', x, event);
        if isKey(G.delta, key_g)
            next_x = G.delta(key_g);
            
            % 获取验证器中的下一个状态
            next_q = V_G.f(key);
            [actual_next_x, actual_next_r, actual_next_R] = deal(next_q{:});
            
            if ismember(event, G.Sigma_uo)
                % 不可观事件验证
                fprintf('   f(%s, %s):\n', stateToString(q), event);
                fprintf('     公式: f(q,σ) = (δ(x,σ), r, R)\n');
                fprintf('     实际: (%d, %s, R)\n', ...
                    actual_next_x, setToString(actual_next_r));
                
                if actual_next_x == next_x && isequal(actual_next_r, r)
                    fprintf('     ? 正确\n');
                else
                    fprintf('     ? 错误\n');
                end
            else
                % 可观事件验证
                fprintf('   f(%s, %s):\n', stateToString(q), event);
                fprintf('     公式: r'' = UR(Next_σ(r)), R'' = {ρ ? Ξ(σ)} ∪ {⊙(r'')}\n');
                
                % 计算期望值
                expected_next_r = UR(Next_sigma(r, event, G.delta), G.delta, G.Sigma_uo, G.X);
                Xi_event = compute_Xi(event, G.delta, G.Sigma_uo, G.X);
                
                expected_next_R = {};
                for k = 1:length(R)
                    rho = R{k};
                    composition = compose_relations(rho, Xi_event);
                    if ~isempty(composition)
                        expected_next_R = add_relation_to_set(expected_next_R, composition);
                    end
                end
                odot_expected = odot_operator(expected_next_r, G.delta, G.Sigma_uo, G.X);
                expected_next_R = add_relation_to_set(expected_next_R, odot_expected);
                
                if isequal(sort(actual_next_r), sort(expected_next_r))
                    fprintf('     r'' = %s ? 正确\n', setToString(actual_next_r));
                else
                    fprintf('     r'' = %s，期望 %s ? 错误\n', ...
                        setToString(actual_next_r), setToString(expected_next_r));
                end
            end
        end
    end
end