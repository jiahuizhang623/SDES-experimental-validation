% ========================================================
% 主程序
% ========================================================

clear variables;
close all;
clc;

fprintf('计算G_U(states=625)相关结构（G_U = G_H || G^）...\n');
fprintf('========================================\n\n');

% 开始计时
global_start_time = tic;
global_timeout = 600; % 10分钟超时

% ========================================================
% 步骤1: 定义所有基础系统
% ========================================================
fprintf('步骤1: 定义所有基础系统...\n');
check_global_timeout(global_start_time, global_timeout, '步骤1');

% 定义基本系统G
G = struct();
G.X = [0, 1, 2, 3, 4];
G.Sigma = {'a', 'b', 'c', 'u'};
G.Sigma_o = {'a', 'b', 'c'};
G.Sigma_uo = {'u'};
G.X0 = [0];
G.S = [3];

% 转移函数
G.delta = cell(length(G.X), length(G.Sigma));
G.delta{1,1} = [2]; G.delta{1,4} = [1];
G.delta{2,1} = [3];
G.delta{3,1} = [4]; G.delta{3,3} = [1];
G.delta{4,1} = [4]; G.delta{4,2} = [2];
G.delta{5,1} = [4];

% 定义G' (带撇号的系统)
G_prime = struct();
G_prime.X = [0, 1, 2, 3, 4];
G_prime.Sigma = {'a''', 'b''', 'c''', 'u'''};
G_prime.Sigma_o = {'a''', 'b''', 'c'''};
G_prime.Sigma_uo = {'u'''};
G_prime.X0 = [0];
G_prime.S = [3];

G_prime.delta = cell(length(G_prime.X), length(G_prime.Sigma));
G_prime.delta{1,1} = [2]; G_prime.delta{1,4} = [1];
G_prime.delta{2,1} = [3];
G_prime.delta{3,1} = [4]; G_prime.delta{3,3} = [1];
G_prime.delta{4,1} = [4]; G_prime.delta{4,2} = [2];
G_prime.delta{5,1} = [4];

% 定义G* 
G_star = struct();
G_star.X = [0, 1, 2, 3, 4];
G_star.Sigma = {'a*', 'b*', 'c*', 'u*'};
G_star.Sigma_o = {'a*', 'b*', 'c*'};
G_star.Sigma_uo = {'u*'};
G_star.X0 = [0];
G_star.S = [3];

G_star.delta = cell(length(G_star.X), length(G_star.Sigma));
G_star.delta{1,1} = [2]; G_star.delta{1,4} = [1];
G_star.delta{2,1} = [3];
G_star.delta{3,1} = [4]; G_star.delta{3,3} = [1];
G_star.delta{4,1} = [4]; G_star.delta{4,2} = [2];
G_star.delta{5,1} = [4];

% 定义G^
G_hat = struct();
G_hat.X = [0, 1, 2, 3, 4];
G_hat.Sigma = {'a^', 'b^', 'c^', 'u^'};
G_hat.Sigma_o = {'a^', 'b^', 'c^'};
G_hat.Sigma_uo = {'u^'};
G_hat.X0 = [0];
G_hat.S = [3];

G_hat.delta = cell(length(G_hat.X), length(G_hat.Sigma));
G_hat.delta{1,1} = [2]; G_hat.delta{1,4} = [1];
G_hat.delta{2,1} = [3];
G_hat.delta{3,1} = [4]; G_hat.delta{3,3} = [1];
G_hat.delta{4,1} = [4]; G_hat.delta{4,2} = [2];
G_hat.delta{5,1} = [4];

fprintf('  所有基础系统定义完成\n');

% 保存到工作区
assignin('base', 'G', G);
assignin('base', 'G_prime', G_prime);
assignin('base', 'G_star', G_star);
assignin('base', 'G_hat', G_hat);

% ========================================================
% 步骤2: 计算G_H = (G || G') || G*
% ========================================================
fprintf('\n步骤2: 计算G_H = (G || G'') || G*\n');
check_global_timeout(global_start_time, global_timeout, '步骤2');

fprintf('  计算G_T = G || G''...\n');
G_T = parallel_composition_detailed(G, G_prime);
fprintf('  G_T: %d个状态\n', length(G_T.X));

fprintf('  计算G_H = G_T || G*...\n');
G_H = parallel_composition_detailed(G_T, G_star);
fprintf('  G_H: %d个状态\n', length(G_H.X));

assignin('base', 'G_T', G_T);
assignin('base', 'G_H', G_H);

% ========================================================
% 步骤3: 计算G_U = G_H || G^
% ========================================================
fprintf('\n步骤3: 计算G_U = G_H || G^\n');
check_global_timeout(global_start_time, global_timeout, '步骤3');

G_U = parallel_composition_detailed(G_H, G_hat);
fprintf('  G_U构建完成: %d个状态 (0-%d)\n', length(G_U.X), length(G_U.X)-1);

% 显示G_U信息
fprintf('\nG_U系统信息：\n');
fprintf('  状态数: %d\n', length(G_U.X));
fprintf('  初始状态: %s\n', mat2str(G_U.X0));
fprintf('  秘密状态数: %d\n', length(G_U.S));
fprintf('  事件总数: %d\n', length(G_U.Sigma));
fprintf('  可观事件数: %d\n', length(G_U.Sigma_o));
fprintf('  不可观事件数: %d\n', length(G_U.Sigma_uo));

assignin('base', 'G_U', G_U);

% ========================================================
% 步骤4: 计算Obs(G_U)
% ========================================================
fprintf('\n步骤4: 计算Obs(G_U)\n');
check_global_timeout(global_start_time, global_timeout, '步骤4');

fprintf('  计算标准观测器...\n');
[Obs_GU, UR_map_GU] = compute_standard_observer(G_U);
fprintf('  Obs(G_U)计算完成: %d个观测器状态\n', length(Obs_GU.X_obs));

assignin('base', 'Obs_GU', Obs_GU);
assignin('base', 'UR_map_GU', UR_map_GU);

% ========================================================
% 步骤5: 计算Cc(G_U, Obs(G_U))
% ========================================================
fprintf('\n步骤5: 计算Cc(G_U, Obs(G_U))\n');
check_global_timeout(global_start_time, global_timeout, '步骤5');

fprintf('  计算并发组合...\n');
try
    V_c_GU = concurrent_composition_with_timeout(G_U, Obs_GU, global_start_time, global_timeout);
    fprintf('  Cc(G_U, Obs(G_U))计算完成: %d个状态\n', length(V_c_GU.X_cc));
    
    % 计算Q^l_U = {(x,e) ∈ X_c | x ∈ S}
    Q_l_U = [];
    for i = 1:size(V_c_GU.X_cc, 1)
        x = V_c_GU.X_cc(i, 1); % G_U状态
        if ismember(x, G_U.S)
            Q_l_U = [Q_l_U; i]; % 保存状态索引
        end
    end
    fprintf('  Q^l_U大小: %d\n', length(Q_l_U));
    
    assignin('base', 'V_c_GU', V_c_GU);
    assignin('base', 'Q_l_U', Q_l_U);
    
catch ME
    fprintf('  计算中断: %s\n', ME.message);
    if strcmp(ME.message, '运行超时')
        fprintf('  已保存部分计算结果到工作区\n');
        return;
    else
        rethrow(ME);
    end
end

% ========================================================
% 步骤6: 计算Obs_a(G_U)
% ========================================================
fprintf('\n步骤6: 计算Obs_a(G_U)\n');
check_global_timeout(global_start_time, global_timeout, '步骤6');

[Obs_a_GU, X0a_obs_GU] = compute_augmented_observer(G_U, Obs_GU, Q_l_U, V_c_GU);
fprintf('  Obs_a(G_U)计算完成: %d个观测器状态\n', length(Obs_a_GU.X_obs));

assignin('base', 'Obs_a_GU', Obs_a_GU);
assignin('base', 'X0a_obs_GU', X0a_obs_GU);

% ========================================================
% 步骤7: 计算Cc(G_U, Obs_a(G_U))
% ========================================================
fprintf('\n步骤7: 计算Cc(G_U, Obs_a(G_U))\n');
check_global_timeout(global_start_time, global_timeout, '步骤7');

V_a_GU = concurrent_composition_a(G_U, Obs_a_GU, X0a_obs_GU);
fprintf('  Cc(G_U, Obs_a(G_U))计算完成: %d个状态\n', length(V_a_GU.X_cc));

% 计算Nr(x,e)映射
Nr_map_GU = compute_Nr_map(Q_l_U, V_c_GU, G_U, Obs_GU);
fprintf('  Nr(x,e)映射计算完成\n');

assignin('base', 'V_a_GU', V_a_GU);
assignin('base', 'Nr_map_GU', Nr_map_GU);

% ========================================================
% 步骤8: 计算Q_{f,?}_U
% ========================================================
fprintf('\n步骤8: 计算Q_{f,?}_U\n');
check_global_timeout(global_start_time, global_timeout, '步骤8');

Q_f_empty_U = compute_Q_f_empty(Q_l_U, V_a_GU, Nr_map_GU, G_U, Obs_a_GU);
fprintf('  Q_{f,?}_U计算完成: %d个状态\n', length(Q_f_empty_U));

assignin('base', 'Q_f_empty_U', Q_f_empty_U);

% ========================================================
% 步骤9: 计算验证器V_FU
% ========================================================
fprintf('\n步骤9: 计算验证器V_FU\n');
check_global_timeout(global_start_time, global_timeout, '步骤9');

V_FU = compute_verifier_FH(V_c_GU, Q_f_empty_U, V_a_GU, Nr_map_GU, Q_l_U, Obs_GU);
fprintf('  验证器V_FU计算完成\n');
fprintf('  第一部分状态数: %d\n', length(V_FU.V1_states));
fprintf('  第二部分状态数: %d\n', length(V_FU.V2_states));

assignin('base', 'V_FU', V_FU);

% ========================================================
% 最终输出
% ========================================================
elapsedTime = toc(global_start_time);
fprintf('\n========================================\n');
fprintf('所有计算完成！\n');
fprintf('总运行时间: %.2f秒 (%.2f分钟)\n', elapsedTime, elapsedTime/60);
fprintf('========================================\n');

% 显示工作区变量
fprintf('\n工作区变量列表:\n');
whos G G_prime G_star G_hat G_T G_H G_U Obs_GU V_c_GU Q_l_U Obs_a_GU V_a_GU Nr_map_GU Q_f_empty_U V_FU

% 辅助函数定义

function check_global_timeout(start_time, timeout, step_name)
    % 严格的超时检查函数
    elapsed = toc(start_time);
    if elapsed > timeout
        fprintf('\n=== 在步骤"%s"运行超时 (%.2f秒 > %.2f秒) ===\n', step_name, elapsed, timeout);
        fprintf('已保存部分计算结果到工作区。\n');
        error('运行超时');
    end
end

function G_result = parallel_composition_detailed(G1, G2)
    % 并行合成两个系统
    % G_result = G1 || G2
  
    [X1_grid, X2_grid] = meshgrid(G1.X, G2.X);
    X_result = (0:(length(G1.X)*length(G2.X)-1))'; % 编号为0到n-1
    
    % 创建状态映射: G_result状态 -> (G1状态, G2状态)
    state_map = [X1_grid(:), X2_grid(:)];
    
    % 合并事件
    Sigma_result = unique([G1.Sigma, G2.Sigma]);
    
    % 分离可观和不可观事件
    Sigma_o_result = unique([G1.Sigma_o, G2.Sigma_o]);
    Sigma_uo_result = unique([G1.Sigma_uo, G2.Sigma_uo]);
    
    % 计算初始状态
    X0_result = [];
    for x1 = G1.X0
        for x2 = G2.X0
            idx = find(all(state_map == [x1, x2], 2));
            X0_result = [X0_result; X_result(idx)];
        end
    end
    
    % 计算秘密状态 (x1∈S1 OR x2∈S2)
    S_result = [];
    for i = 1:size(state_map, 1)
        x1 = state_map(i, 1);
        x2 = state_map(i, 2);
        if ismember(x1, G1.S) || ismember(x2, G2.S)
            S_result = [S_result; X_result(i)];
        end
    end
    
    % 创建转移函数
    delta_result = cell(length(X_result), length(Sigma_result));
    
    % 为每个结果状态创建事件映射
    event_map1 = containers.Map(G1.Sigma, 1:length(G1.Sigma));
    event_map2 = containers.Map(G2.Sigma, 1:length(G2.Sigma));
    
    for i = 1:size(state_map, 1)
        x1 = state_map(i, 1);
        x2 = state_map(i, 2);
        result_state = X_result(i);
        
        % 查找x1在G1中的索引
        x1_idx = find(G1.X == x1);
        x2_idx = find(G2.X == x2);
        
        % 处理所有事件
        for e_idx = 1:length(Sigma_result)
            event = Sigma_result{e_idx};
            
            next_states = [];
            
            % 检查事件是否在两个系统中都存在
            has_in_G1 = isKey(event_map1, event);
            has_in_G2 = isKey(event_map2, event);
            
            if has_in_G1 && has_in_G2
                % 同步转移
                e1_idx = event_map1(event);
                e2_idx = event_map2(event);
                
                nexts1 = G1.delta{x1_idx, e1_idx};
                nexts2 = G2.delta{x2_idx, e2_idx};
                
                if ~isempty(nexts1) && ~isempty(nexts2)
                    for n1 = nexts1
                        for n2 = nexts2
                            % 找到对应的结果状态
                            idx = find(all(state_map == [n1, n2], 2));
                            if ~isempty(idx)
                                next_states = [next_states; X_result(idx)];
                            end
                        end
                    end
                end
                
            elseif has_in_G1 && ~has_in_G2
                % 只有G1转移
                e1_idx = event_map1(event);
                nexts1 = G1.delta{x1_idx, e1_idx};
                
                if ~isempty(nexts1)
                    for n1 = nexts1
                        % G2状态不变
                        idx = find(all(state_map == [n1, x2], 2));
                        if ~isempty(idx)
                            next_states = [next_states; X_result(idx)];
                        end
                    end
                end
                
            elseif ~has_in_G1 && has_in_G2
                % 只有G2转移
                e2_idx = event_map2(event);
                nexts2 = G2.delta{x2_idx, e2_idx};
                
                if ~isempty(nexts2)
                    for n2 = nexts2
                        % G1状态不变
                        idx = find(all(state_map == [x1, n2], 2));
                        if ~isempty(idx)
                            next_states = [next_states; X_result(idx)];
                        end
                    end
                end
            end
            
            delta_result{i, e_idx} = unique(next_states);
        end
    end
    
    % 构建结果系统
    G_result = struct();
    G_result.X = X_result';
    G_result.Sigma = Sigma_result;
    G_result.Sigma_o = Sigma_o_result;
    G_result.Sigma_uo = Sigma_uo_result;
    G_result.X0 = unique(X0_result)';
    G_result.S = unique(S_result)';
    G_result.delta = delta_result;
    G_result.state_map = state_map; % 保存映射关系
end

function UR = compute_UR(G, Q)
    % 计算不可观可达集合 UR(Q)
    
    UR = [];
    queue = Q(:); % 转换为列向量
    visited = false(1, length(G.X));
    
    % 标记初始状态
    for q = Q
        idx = find(G.X == q);
        if ~isempty(idx) && ~visited(idx)
            visited(idx) = true;
            UR = [UR, q];
        end
    end
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        
        current_idx = find(G.X == current);
        
        % 处理所有不可观事件
        for uo_event = G.Sigma_uo
            event = uo_event{1};
            event_idx = find(strcmp(G.Sigma, event));
            
            if ~isempty(event_idx)
                next_states = G.delta{current_idx, event_idx};
                
                if ~isempty(next_states)
                    for next_state = next_states
                        next_idx = find(G.X == next_state);
                        if ~isempty(next_idx) && ~visited(next_idx)
                            visited(next_idx) = true;
                            UR = [UR, next_state];
                            queue = [queue; next_state];
                        end
                    end
                end
            end
        end
    end
    
    UR = unique(UR);
end

function [Obs, UR_map] = compute_standard_observer(G)
    % 计算标准观测器 Obs(G) = (X_obs, Σ_obs, δ_obs, X_{0,obs})
    
    % 初始不确定集合
    X0_obs = {compute_UR(G, G.X0)};
    
    % 初始化
    X_obs = {};
    delta_obs = {};
    UR_map = containers.Map('KeyType', 'char', 'ValueType', 'any');
    
    queue = X0_obs;
    processed = {};
    
    while ~isempty(queue)
        current_set = queue{1};
        queue(1) = [];
        
        % 检查是否已处理
        set_str = mat2str(sort(current_set));
        if ismember(set_str, processed)
            continue;
        end
        
        % 添加到已处理
        processed{end+1} = set_str;
        X_obs{end+1} = current_set;
        UR_map(set_str) = current_set;
        
        % 为每个可观事件计算转移
        delta_obs{end+1} = cell(1, length(G.Sigma_o));
        
        for e_idx = 1:length(G.Sigma_o)
            event = G.Sigma_o{e_idx};
            
            % 计算δ_obs(x_obs, σ_obs) = UR({x' ∈ X | ? x ∈ x_obs: x' ∈ δ(x, σ)})
            next_set = [];
            
            for x = current_set
                x_idx = find(G.X == x);
                event_idx = find(strcmp(G.Sigma, event));
                
                if ~isempty(event_idx)
                    next_states = G.delta{x_idx, event_idx};
                    if ~isempty(next_states)
                        next_set = [next_set, next_states];
                    end
                end
            end
            
            if ~isempty(next_set)
                next_UR = compute_UR(G, unique(next_set));
                
                % 添加到队列等待处理
                queue{end+1} = next_UR;
                
                % 记录转移
                delta_obs{end}{e_idx} = next_UR;
            else
                delta_obs{end}{e_idx} = [];
            end
        end
    end
    
    % 构建观测器
    Obs = struct();
    Obs.X_obs = X_obs;
    Obs.Sigma_obs = G.Sigma_o;
    Obs.delta_obs = delta_obs;
    Obs.X0_obs = X0_obs;
end

function V_c = concurrent_composition_with_timeout(G, Obs, start_time, timeout)
    % 带超时检查的并发组合计算
    
    X_c = [];
    X0_c = [];
    
    fprintf('    创建状态对...\n');
    
    % 创建所有可能的状态对
    total_pairs = length(G.X) * length(Obs.X_obs);
    fprintf('    总状态对数: %d\n', total_pairs);
    
    % 分批处理以避免内存溢出
    batch_size = 10000; 
    num_batches = ceil(total_pairs / batch_size);
    
    for batch = 1:num_batches
        % 检查超时
        elapsed = toc(start_time);
        if elapsed > timeout
            fprintf('\n=== 在并发组合计算中运行超时 (%.2f秒 > %.2f秒) ===\n', elapsed, timeout);
            error('运行超时');
        end
        
        start_idx = (batch-1) * batch_size + 1;
        end_idx = min(batch * batch_size, total_pairs);
        
        % 计算当前批的状态对
        for idx = start_idx:end_idx
            % 计算对应的G状态和观测器状态索引
            obs_idx = ceil(idx / length(G.X));
            x_idx = mod(idx-1, length(G.X)) + 1;
            x = G.X(x_idx);
            X_c = [X_c; x, obs_idx];
        end
        
        if mod(batch, 10) == 0 || batch == num_batches
            fprintf('    批次 %d/%d 完成\n', batch, num_batches);
        end
    end
    
    fprintf('    状态对创建完成\n');
    
    % 初始状态: X_{0,c} = ∪_{x0∈X0} {(x0, UR(X0))}
    initial_obs_set = Obs.X0_obs{1};
    initial_obs_idx = find_obs_index(Obs, initial_obs_set);
    
    for x0 = G.X0
        idx = find(all(X_c == [x0, initial_obs_idx], 2));
        if ~isempty(idx)
            X0_c = [X0_c; idx];
        end
    end
    
    % 事件集合
    Sigma_c = {};
    
    for i = 1:length(G.Sigma_o)
        sigma = G.Sigma_o{i};
        sigma_prime = sigma; % P(sigma) = sigma
        Sigma_c{end+1} = {sigma, sigma_prime};
    end
    
    % 不可观事件对: {(σ, ε) | σ ∈ Σ_uo}
    for i = 1:length(G.Sigma_uo)
        sigma = G.Sigma_uo{i};
        Sigma_c{end+1} = {sigma, 'ε'};
    end
    
    % 转移函数 δ_c
    delta_c = cell(size(X_c, 1), length(Sigma_c));
    
    fprintf('    计算转移函数...\n');
    
    % 分批计算转移函数
    for batch = 1:num_batches
        % 检查超时
        elapsed = toc(start_time);
        if elapsed > timeout
            fprintf('\n=== 在转移函数计算中运行超时 (%.2f秒 > %.2f秒) ===\n', elapsed, timeout);
            error('运行超时');
        end
        
        start_idx = (batch-1) * batch_size + 1;
        end_idx = min(batch * batch_size, size(X_c, 1));
        
        for i = start_idx:end_idx
            x = X_c(i, 1);
            obs_idx = X_c(i, 2);
            
            x_idx = find(G.X == x);
            
            for e_idx = 1:length(Sigma_c)
                event_pair = Sigma_c{e_idx};
                sigma = event_pair{1};
                sigma_prime = event_pair{2};
                
                next_states = [];
                
                if strcmp(sigma_prime, 'ε')
                    % 不可观事件: (σ, ε)
                    event_idx = find(strcmp(G.Sigma, sigma));
                    if ~isempty(event_idx)
                        nexts_G = G.delta{x_idx, event_idx};
                        
                        if ~isempty(nexts_G)
                            for next_x = nexts_G
                                % 找到对应的状态对
                                idx = find(all(X_c == [next_x, obs_idx], 2));
                                if ~isempty(idx)
                                    next_states = [next_states; idx];
                                end
                            end
                        end
                    end
                    
                else
                    % 可观事件: (σ, σ')
                    event_idx = find(strcmp(G.Sigma, sigma));
                    obs_event_idx = find(strcmp(Obs.Sigma_obs, sigma_prime));
                    
                    if ~isempty(event_idx) && ~isempty(obs_event_idx)
                        nexts_G = G.delta{x_idx, event_idx};
                        next_obs_set = Obs.delta_obs{obs_idx}{obs_event_idx};
                        
                        if ~isempty(nexts_G) && ~isempty(next_obs_set)
                            % 找到观测器状态索引
                            next_obs_idx = find_obs_index(Obs, next_obs_set);
                            
                            for next_x = nexts_G
                                idx = find(all(X_c == [next_x, next_obs_idx], 2));
                                if ~isempty(idx)
                                    next_states = [next_states; idx];
                                end
                            end
                        end
                    end
                end
                
                delta_c{i, e_idx} = unique(next_states);
            end
        end
        
        if mod(batch, 10) == 0 || batch == num_batches
            fprintf('    批次 %d/%d 转移计算完成\n', batch, num_batches);
        end
    end
    
    V_c = struct();
    V_c.X_cc = X_c;
    V_c.Sigma_cc = Sigma_c;
    V_c.delta_cc = delta_c;
    V_c.X0_cc = unique(X0_c);
end

function idx = find_obs_index(Obs, obs_set)
    % 在观测器中找到对应状态集合的索引
    for i = 1:length(Obs.X_obs)
        if isequal(sort(Obs.X_obs{i}), sort(obs_set))
            idx = i;
            return;
        end
    end
    idx = 0; % 未找到
end

function [Obs_a, X0a_obs] = compute_augmented_observer(G, Obs, Q_l, V_c)
    % 计算增强观测器 Obs_a(G)
    
    % 标准观测器的初始状态
    X0a_obs = Obs.X0_obs;
    
    % 对于每个Q_l中的状态，计算e\S
    for i = 1:length(Q_l)
        state_idx = Q_l(i);
        obs_idx = V_c.X_cc(state_idx, 2); % 观测器状态索引
        obs_set = Obs.X_obs{obs_idx}; % 对应的状态集合
        
        % 计算 e\S (从obs_set中移除秘密状态)
        e_without_S = setdiff(obs_set, G.S);
        
        if ~isempty(e_without_S)
            % 检查是否已存在
            is_new = true;
            for j = 1:length(X0a_obs)
                if isequal(sort(X0a_obs{j}), sort(e_without_S))
                    is_new = false;
                    break;
                end
            end
            
            if is_new
                X0a_obs{end+1} = e_without_S;
            end
        end
    end
    
    % 使用扩展的初始状态重新计算观测器
    % 初始化
    X_obs_a = {};
    delta_obs_a = {};
    
    queue = X0a_obs;
    processed = {};
    
    while ~isempty(queue)
        current_set = queue{1};
        queue(1) = [];
        
        % 检查是否已处理
        set_str = mat2str(sort(current_set));
        if ismember(set_str, processed)
            continue;
        end
        
        % 添加到已处理
        processed{end+1} = set_str;
        X_obs_a{end+1} = current_set;
        
        % 为每个可观事件计算转移
        delta_obs_a{end+1} = cell(1, length(G.Sigma_o));
        
        for e_idx = 1:length(G.Sigma_o)
            event = G.Sigma_o{e_idx};
            
            % 计算δ_obs(x_obs, σ_obs) = UR({x' ∈ X | ? x ∈ x_obs: x' ∈ δ(x, σ)})
            next_set = [];
            
            for x = current_set
                x_idx = find(G.X == x);
                event_idx = find(strcmp(G.Sigma, event));
                
                if ~isempty(event_idx)
                    next_states = G.delta{x_idx, event_idx};
                    if ~isempty(next_states)
                        next_set = [next_set, next_states];
                    end
                end
            end
            
            if ~isempty(next_set)
                next_UR = compute_UR(G, unique(next_set));
                
                % 添加到队列等待处理
                queue{end+1} = next_UR;
                
                % 记录转移
                delta_obs_a{end}{e_idx} = next_UR;
            else
                delta_obs_a{end}{e_idx} = [];
            end
        end
    end
    
    % 构建增强观测器
    Obs_a = struct();
    Obs_a.X_obs = X_obs_a;
    Obs_a.Sigma_obs = G.Sigma_o;
    Obs_a.delta_obs = delta_obs_a;
    Obs_a.X0_obs = X0a_obs;
end

function V_a = concurrent_composition_a(G, Obs_a, X0a_obs)
    % 计算 Cc(G, Obs_a(G)) = (X_a, Σ_a, δ_a, X_{0,a})
    % 初始状态: X_{0,a} = ∪_{(x,e) ∈ Q^l} {N_r(x, e)}
    
    % 首先计算标准并发组合
    V_a = concurrent_composition(G, Obs_a);
    
    % 更新初始状态为X0a_obs对应的状态
    X0_a = [];
    for i = 1:length(X0a_obs)
        obs_set = X0a_obs{i};
        obs_idx = find_obs_index(Obs_a, obs_set);
        
        if obs_idx > 0
            for x0 = G.X0
                idx = find(all(V_a.X_cc == [x0, obs_idx], 2));
                if ~isempty(idx)
                    X0_a = [X0_a; idx];
                end
            end
        end
    end
    
    V_a.X0_cc = unique(X0_a);
end

function Nr_map = compute_Nr_map(Q_l, V_c, G, Obs)
    % 计算Nr(x,e)映射
    % Nr(x,e) 应该是 (x, e\S) 对应的状态
    
    Nr_map = containers.Map('KeyType', 'double', 'ValueType', 'any');
    
    for i = 1:length(Q_l)
        state_idx = Q_l(i);
        x = V_c.X_cc(state_idx, 1);
        obs_idx = V_c.X_cc(state_idx, 2);
        
        % 获取观测器状态集合
        obs_set = Obs.X_obs{obs_idx};
        
        % 计算 e\S
        e_without_S = setdiff(obs_set, G.S);
        
        % 在标准观测器中找到对应的索引
        nr_obs_idx = find_obs_index(Obs, e_without_S);
        
        if nr_obs_idx > 0
            % 找到对应的状态对
            idx = find(all(V_c.X_cc == [x, nr_obs_idx], 2));
            if ~isempty(idx)
                Nr_map(state_idx) = idx;
            end
        end
    end
end

function Q_f_empty = compute_Q_f_empty(Q_l, V_a, Nr_map, G, Obs_a)
    % 计算 Q_{f,?}
    
    Q_f_empty = [];
    
    for i = 1:length(Q_l)
        state_idx = Q_l(i);
        
        % 检查是否有对应的Nr(x,e)
        if isKey(Nr_map, state_idx)
            nr_state = Nr_map(state_idx);
            
            % 检查Nr(x,e)是否在V_a的初始状态中
            if ismember(nr_state, V_a.X0_cc)
                % 检查是否能到达包含空集的状态
                if can_reach_empty_set(V_a, nr_state, Obs_a)
                    Q_f_empty = [Q_f_empty; state_idx];
                end
            end
        end
    end
    
    Q_f_empty = unique(Q_f_empty);
end

function result = can_reach_empty_set(V_a, start_state, Obs_a)
    % 检查是否能到达包含空集的状态
    
    result = false;
    queue = start_state;
    visited = false(1, size(V_a.X_cc, 1));
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        
        if visited(current)
            continue;
        end
        
        visited(current) = true;
        
        % 检查当前状态是否包含空集
        obs_idx = V_a.X_cc(current, 2);
        obs_set = Obs_a.X_obs{obs_idx};
        
        if isempty(obs_set)
            result = true;
            return;
        end
        
        % 添加所有后继状态
        for e_idx = 1:length(V_a.Sigma_cc)
            nexts = V_a.delta_cc{current, e_idx};
            for next_state = nexts'
                if ~visited(next_state)
                    queue = [queue; next_state];
                end
            end
        end
    end
end

function V_FH = compute_verifier_FH(V_c, Q_f_empty, V_a, Nr_map, Q_l, Obs)
    % 计算验证器 V_FH
    
    % 第一部分: 从Cc(G, Obs(G))中删除从Q_f_empty出发的转移，并保留可达部分
    V1 = struct();
    V1.X_cc = V_c.X_cc;
    V1.Sigma_cc = V_c.Sigma_cc;
    V1.delta_cc = V_c.delta_cc;
    V1.X0_cc = V_c.X0_cc; 
    
    if ~isempty(Q_f_empty)
        % 删除从Q_f_empty状态出发的所有转移
        for i = 1:length(Q_f_empty)
            state_idx = Q_f_empty(i);
            for e_idx = 1:length(V1.Sigma_cc)
                V1.delta_cc{state_idx, e_idx} = [];
            end
        end
    end
    
    % 计算可达部分
    reachable_states = compute_reachable_states(V1);
    V1_states = reachable_states;
    
    % 第二部分: 从Cc(G, Obs_a(G))中取从Nr(x,e)出发可达的部分
    V2_states = [];
    
    % 检查是否有有效的Nr(x,e)映射
    if ~isempty(Q_f_empty)
        % 收集所有Nr(x,e)作为初始状态
        V2_initial_states = [];
        for i = 1:length(Q_f_empty)
            state_idx = Q_f_empty(i);
            if isKey(Nr_map, state_idx)
                nr_state = Nr_map(state_idx);
                if ~ismember(nr_state, V2_initial_states)
                    V2_initial_states = [V2_initial_states; nr_state];
                end
            end
        end
        
        % 从这些初始状态计算可达部分
        if ~isempty(V2_initial_states)
            V2_states = compute_reachable_from_initial(V_a, V2_initial_states);
        end
    end
    
    % 构建验证器
    V_FH = struct();
    V_FH.V1 = V1;
    V_FH.V1_states = V1_states;
    V_FH.V1_num_states = length(V1_states);
    V_FH.V2_states = V2_states;
    V_FH.V2_num_states = length(V2_states);
    V_FH.combined_states = length(V1_states) + length(V2_states);
    
    if isempty(Q_f_empty)
        V_FH.is_empty = true;
        V_FH.note = 'Q_f_empty为空';
    else
        V_FH.is_empty = false;
        V_FH.note = '验证器由两部分组成';
    end
end

function reachable = compute_reachable_states(V)
    % 计算可达状态
    reachable = [];
    
    % 检查V是否包含必要的字段
    if ~isfield(V, 'X0_cc') || isempty(V.X0_cc)
        return;
    end
    
    queue = V.X0_cc(:);
    visited = false(1, size(V.X_cc, 1));
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        
        if ~visited(current)
            visited(current) = true;
            reachable = [reachable, current];
            
            % 添加所有后继状态
            if isfield(V, 'delta_cc')
                for e_idx = 1:length(V.Sigma_cc)
                    nexts = V.delta_cc{current, e_idx};
                    for next_state = nexts'
                        if ~visited(next_state)
                            queue = [queue; next_state];
                        end
                    end
                end
            end
        end
    end
end

function reachable = compute_reachable_from_initial(V, initial_states)
    % 从给定的初始状态计算可达状态
    reachable = [];
    
    if isempty(initial_states)
        return;
    end
    
    queue = initial_states(:);
    visited = false(1, size(V.X_cc, 1));
    
    while ~isempty(queue)
        current = queue(1);
        queue(1) = [];
        
        if ~visited(current)
            visited(current) = true;
            reachable = [reachable, current];
            
            % 添加所有后继状态
            if isfield(V, 'delta_cc')
                for e_idx = 1:length(V.Sigma_cc)
                    nexts = V.delta_cc{current, e_idx};
                    for next_state = nexts'
                        if ~visited(next_state)
                            queue = [queue; next_state];
                        end
                    end
                end
            end
        end
    end
end