function main()
    
    total_start_time = tic;
    
    try
        fprintf('开始计算...\n');
        fprintf('========================================\n\n');
        
        % 1. 定义系统
        fprintf('步骤1: 定义系统G和G''\n');
        [G, G_prime] = define_systems_correct();
        
        % 2. 并行合成
        fprintf('\n步骤2: 并行合成G和G''\n');
        G_T = parallel_composition_correct(G, G_prime);
        fprintf('G_T: %d个状态', G_T.num_states);
        
        % 显示一些信息
        fprintf('G_T的事件: %s\n', strjoin(G_T.events, ', '));
        fprintf('可观事件: %s\n', strjoin(G_T.observable_events, ', '));
        fprintf('不可观事件: %s\n', strjoin(G_T.unobservable_events, ', '));
        
        % 3. 计算Obs(G_T)
        fprintf('步骤3: 计算Obs(G_T)\n');
        Obs_G_T = compute_observer_correct(G_T);
        fprintf('Obs(G_T): %d个状态\n\n', length(Obs_G_T.states));
        
        % 4. 计算Cc(G_T, Obs(G_T))
        fprintf('步骤4: 计算Cc(G_T, Obs(G_T))\n');
        Cc_Obs_G_T = compute_cc_correct(G_T, Obs_G_T);
        fprintf('Cc(G_T, Obs(G_T))');
        
        % 5. 计算Q^l
        fprintf('步骤5: 计算Q^l\n');
        Q_l_T = compute_Q_l_correct(Cc_Obs_G_T, G_T);
        fprintf('Q^l: %d个状态\n', length(Q_l_T));
        if length(Q_l_T) > 0
            fprintf('示例: (%s, {%s})\n\n', ...
                Q_l_T{1}{1}, strjoin(Q_l_T{1}{2}, ', '));
        end
        
        % 6. 计算Obs_a(G_T)
        fprintf('步骤6: 计算Obs_a(G_T)\n');
        Obs_a_G_T = compute_observer_a_correct(G_T, Obs_G_T, Q_l_T);
        fprintf('Obs_a(G_T): %d个初始状态\n\n', length(Obs_a_G_T.init_states));
        
        % 7. 计算Cc(G_T, Obs_a(G_T))
        fprintf('步骤7: 计算Cc(G_T, Obs_a(G_T))\n');
        Cc_Obs_a_G_T = compute_cc_a_correct(G_T, Obs_a_G_T, Q_l_T);
        fprintf('Cc(G_T, Obs_a(G_T))');
        
        % 8. 计算Q_{f,?}
        fprintf('步骤8: 计算Q_{f,?}\n');
        Q_f_empty = compute_Q_f_empty_correct(Cc_Obs_a_G_T, Q_l_T);
        
        
        % 9. 计算验证器V_FT
        fprintf('步骤9: 计算验证器V_FT\n');
        V_FT = compute_verifier_correct(Cc_Obs_G_T, Cc_Obs_a_G_T, Q_f_empty);
        fprintf('V_FT: 共有%d状态\n', ...
            length(V_FT.part1.states));
        
        % 保存结果
        save_results_correct(G, G_prime, G_T, Obs_G_T, Cc_Obs_G_T, ...
            Obs_a_G_T, Cc_Obs_a_G_T, Q_l_T, Q_f_empty, V_FT);
        
        fprintf('========================================\n');
        fprintf('所有计算完成！\n');
        fprintf('总计算时间: %.4f 秒\n', toc(total_start_time));
        
    catch ME
        fprintf('\n错误: %s\n', ME.message);
        for i = 1:length(ME.stack)
            fprintf('  %s (行 %d)\n', ME.stack(i).name, ME.stack(i).line);
        end
        fprintf('已用时间: %.2f 秒\n', toc(total_start_time));
    end
end

function [G, G_prime] = define_systems_correct()
    % 定义系统G
    G.name = 'G';
    G.states = {'0', '1', '2', '3', '4'};
    G.init_state = '0';
    G.events = {'a', 'b', 'c', 'u'};
    G.observable_events = {'a', 'b', 'c'};
    G.unobservable_events = {'u'};
    G.secret_states = {'3'};
    
    % 转移函数
    G.transitions = {
        {'0', 'a', '2'};
        {'2', 'a', '4'};
        {'4', 'a', '4'};
        {'0', 'u', '1'};
        {'1', 'a', '3'};
        {'3', 'a', '4'};
        {'2', 'c', '1'};
        {'3', 'b', '2'};
    };
    
    % 定义系统G'
    G_prime.name = 'G_prime';
    G_prime.states = {'0', '1', '2', '3', '4'};
    G_prime.init_state = '0';
    G_prime.events = {'a_', 'b_', 'c_', 'u_'};
    G_prime.observable_events = {'a_', 'b_', 'c_'};
    G_prime.unobservable_events = {'u_'};
    G_prime.secret_states = {'3'};
    
    G_prime.transitions = {
        {'0', 'a_', '2'};
        {'2', 'a_', '4'};
        {'4', 'a_', '4'};
        {'0', 'u_', '1'};
        {'1', 'a_', '3'};
        {'3', 'a_', '4'};
        {'2', 'c_', '1'};
        {'3', 'b_', '2'};
    };
end

function G_T = parallel_composition_correct(G, G_prime)
    
    fprintf('执行并行合成...\n');
    
    % 生成状态对
    state_pairs = {};
    for i = 1:length(G.states)
        for j = 1:length(G_prime.states)
            state_key = sprintf('(%s,%s)', G.states{i}, G_prime.states{j});
            state_pairs{end+1} = state_key;
        end
    end
    
    G_T.name = 'G_T';
    G_T.states = state_pairs;
    G_T.num_states = length(state_pairs);
    
    % 初始状态
    G_T.init_state = sprintf('(%s,%s)', G.init_state, G_prime.init_state);
    
    % 事件集：两个系统的事件的并集
    G_T.events = {};
    
    % 添加G的事件
    for i = 1:length(G.events)
        G_T.events{end+1} = G.events{i};
    end
    
    % 添加G'的事件
    for i = 1:length(G_prime.events)
        G_T.events{end+1} = G_prime.events{i};
    end
    
    % 可观事件和不可观事件
    G_T.observable_events = {};
    G_T.unobservable_events = {};
    
    % G的可观事件
    for i = 1:length(G.observable_events)
        G_T.observable_events{end+1} = G.observable_events{i};
    end
    
    % G'的可观事件
    for i = 1:length(G_prime.observable_events)
        G_T.observable_events{end+1} = G_prime.observable_events{i};
    end
    
    % G的不可观事件
    for i = 1:length(G.unobservable_events)
        G_T.unobservable_events{end+1} = G.unobservable_events{i};
    end
    
    % G'的不可观事件
    for i = 1:length(G_prime.unobservable_events)
        G_T.unobservable_events{end+1} = G_prime.unobservable_events{i};
    end
    
    % 秘密状态
    G_T.secret_states = {};
    for i = 1:length(state_pairs)
        state_str = state_pairs{i};
        if contains(state_str, '(3,')
            G_T.secret_states{end+1} = state_str;
        end
    end
    
    % 构建转移函数
    G_T.transitions = {};
    
    for i = 1:length(state_pairs)
        current_state = state_pairs{i};
        
        % 解析当前状态
        tokens = strsplit(current_state(2:end-1), ',');
        s1 = tokens{1};  % G状态
        s2 = tokens{2};  % G'状态
        
        % 1. G的事件转移
        for j = 1:length(G.events)
            event = G.events{j};
            
            % 在G中查找转移
            g_next = get_next_state(G, s1, event);
            if ~isempty(g_next)
                next_state = sprintf('(%s,%s)', g_next, s2);  % G'状态不变
                G_T.transitions{end+1} = {current_state, event, next_state};
            end
        end
        
        % 2. G'的事件转移
        for j = 1:length(G_prime.events)
            event = G_prime.events{j};
            
            % 在G'中查找转移
            g_prime_next = get_next_state(G_prime, s2, event);
            if ~isempty(g_prime_next)
                next_state = sprintf('(%s,%s)', s1, g_prime_next);  % G状态不变
                G_T.transitions{end+1} = {current_state, event, next_state};
            end
        end
    end
    
    fprintf('并行合成完成：%d状态', G_T.num_states);
    
    % 辅助函数
    function next_state = get_next_state(sys, current, event)
        next_state = '';
        for k = 1:length(sys.transitions)
            trans = sys.transitions{k};
            if strcmp(trans{1}, current) && strcmp(trans{2}, event)
                next_state = trans{3};
                break;
            end
        end
    end
end

function Obs = compute_observer_correct(system)
    % 计算Observer
    
    fprintf('计算Observer...\n');
    
    % 辅助函数：计算UR（不可观可达）
    function UR_set = UR(Q)
        UR_set = Q;
        changed = true;
        
        while changed
            changed = false;
            new_set = UR_set;
            
            for i = 1:length(UR_set)
                state = UR_set{i};
                
                % 查找通过不可观事件可达的状态
                for t = 1:length(system.transitions)
                    trans = system.transitions{t};
                    if strcmp(trans{1}, state) && ...
                       ismember(trans{2}, system.unobservable_events)
                        
                        if ~ismember(trans{3}, new_set)
                            new_set{end+1} = trans{3};
                            changed = true;
                        end
                    end
                end
            end
            
            UR_set = unique(new_set);
        end
    end
    
    % 初始状态
    X0 = {system.init_state};
    X0_obs = UR(X0);
    
    % BFS构建Observer
    X_obs = {};
    delta_obs = {};
    visited = {};
    
    queue = {X0_obs};
    
    while ~isempty(queue)
        current_set = queue{1};
        queue(1) = [];
        
        current_key = strjoin(sort(current_set), '|');
        if ismember(current_key, visited)
            continue;
        end
        
        visited{end+1} = current_key;
        X_obs{end+1} = current_set;
        
        % 对于每个可观事件
        for e_idx = 1:length(system.observable_events)
            event = system.observable_events{e_idx};
            
            % 计算post(current_set, event)
            post_set = {};
            for s_idx = 1:length(current_set)
                state = current_set{s_idx};
                
                % 查找从该状态通过该事件可达的状态
                for t = 1:length(system.transitions)
                    trans = system.transitions{t};
                    if strcmp(trans{1}, state) && strcmp(trans{2}, event)
                        post_set{end+1} = trans{3};
                    end
                end
            end
            
            if ~isempty(post_set)
                % 计算UR(post_set)
                next_set = UR(unique(post_set));
                
                % 添加转移
                delta_obs{end+1} = {current_set, event, next_set};
                
                % 添加到队列
                next_key = strjoin(sort(next_set), '|');
                if ~ismember(next_key, visited)
                    queue{end+1} = next_set;
                end
            end
        end
    end
    
    % 构建Observer
    Obs.name = sprintf('Obs(%s)', system.name);
    Obs.states = X_obs;
    Obs.events = system.observable_events;
    Obs.transitions = delta_obs;
    Obs.init_state = X0_obs;
    
    fprintf('Observer完成：%d个状态\n', length(X_obs));
end

function Cc = compute_cc_correct(system, observer)
    % 计算Cc(系统, Observer) - 并发合成
    
    fprintf('计算并发合成Cc...\n');
    
    % 初始状态
    X0_c = {};
    X0_c{1} = {system.init_state, observer.init_state};
    
    % BFS构建
    Cc.name = sprintf('Cc(%s, %s)', system.name, observer.name);
    Cc.states = {};
    Cc.transitions = {};
    Cc.init_states = X0_c;
    
    queue = X0_c;
    visited = {};
    
    while ~isempty(queue)
        current = queue{1};
        queue(1) = [];
        
        current_key = sprintf('%s|%s', current{1}, strjoin(sort(current{2}), '|'));
        if ismember(current_key, visited)
            continue;
        end
        
        visited{end+1} = current_key;
        Cc.states{end+1} = current;
        
        x = current{1};  % 系统状态
        e = current{2};  % Observer状态
        
        % 1. 处理可观事件（同步）
        for i = 1:length(system.observable_events)
            event = system.observable_events{i};
            
            % 在系统中查找转移
            next_x_candidates = {};
            for t = 1:length(system.transitions)
                trans = system.transitions{t};
                if strcmp(trans{1}, x) && strcmp(trans{2}, event)
                    next_x_candidates{end+1} = trans{3};
                end
            end
            
            % 在Observer中查找转移
            next_e = {};
            for t = 1:length(observer.transitions)
                trans = observer.transitions{t};
                if isequal(trans{1}, e) && strcmp(trans{2}, event)
                    next_e = trans{3};
                    break;
                end
            end
            
            if ~isempty(next_x_candidates) && ~isempty(next_e)
                % 创建同步事件
                for nx = unique(next_x_candidates)
                    next_state = {nx{1}, next_e};
                    
                   
                    event_cc = sprintf('(%s,%s)', event, event);
                    
                    Cc.transitions{end+1} = {current, event_cc, next_state};
                    
                    next_key = sprintf('%s|%s', nx{1}, strjoin(sort(next_e), '|'));
                    if ~ismember(next_key, visited)
                        queue{end+1} = next_state;
                    end
                end
            end
        end
        
        % 2. 处理不可观事件
        for i = 1:length(system.unobservable_events)
            event = system.unobservable_events{i};
            
            % 在系统中查找转移
            next_x_candidates = {};
            for t = 1:length(system.transitions)
                trans = system.transitions{t};
                if strcmp(trans{1}, x) && strcmp(trans{2}, event)
                    next_x_candidates{end+1} = trans{3};
                end
            end
            
            if ~isempty(next_x_candidates)
                for nx = unique(next_x_candidates)
                    next_state = {nx{1}, e}; 
                    
                    % 事件格式：(σ,ε)
                    event_cc = sprintf('(%s,eps)', event);
                    
                    Cc.transitions{end+1} = {current, event_cc, next_state};
                    
                    next_key = sprintf('%s|%s', nx{1}, strjoin(sort(e), '|'));
                    if ~ismember(next_key, visited)
                        queue{end+1} = next_state;
                    end
                end
            end
        end
    end
    
    fprintf('并发合成完成');
end

function Q_l = compute_Q_l_correct(Cc, system)
    % 计算Q^l 
    
    Q_l = {};
    
    for i = 1:length(Cc.states)
        state = Cc.states{i};
        x = state{1};  % 系统状态
        
        % 检查x是否是秘密状态
        if ismember(x, system.secret_states)
            Q_l{end+1} = state;
        end
    end
end

function Obs_a = compute_observer_a_correct(system, observer, Q_l)
    % 计算增强观测器Obs_a
    
    % 初始状态集合
    X0a_obs = {observer.init_state};
    
    % 添加来自Q^l的初始状态
    for i = 1:length(Q_l)
        e = Q_l{i}{2};  % 估计状态集合
        
        % 移除秘密状态
        e_without_secret = {};
        for j = 1:length(e)
            state_str = e{j};
            if ~ismember(state_str, system.secret_states)
                e_without_secret{end+1} = state_str;
            end
        end
        
        if ~isempty(e_without_secret)
            X0a_obs{end+1} = e_without_secret;
        end
    end
    
    Obs_a = observer;
    Obs_a.name = sprintf('Obs_a(%s)', system.name);
    Obs_a.init_states = X0a_obs;
end

function Cc_a = compute_cc_a_correct(system, observer_a, Q_l)
    
    X0_a = Q_l;
    
    Cc_a = compute_cc_correct(system, observer_a);
    Cc_a.name = sprintf('Cc(%s, %s)', system.name, observer_a.name);
    Cc_a.init_states = X0_a;
end

function Q_f_empty = compute_Q_f_empty_correct(Cc_a, Q_l)
    % 计算Q_{f,?}
    
    Q_f_empty = {};
    
    for i = 1:length(Q_l)
        state = Q_l{i};
        
        % 检查是否存在从该状态出发到达空估计的路径
        found_empty = false;
        
        queue = {state};
        visited = {};
        
        while ~isempty(queue) && ~found_empty
            current = queue{1};
            queue(1) = [];
            
            current_key = sprintf('%s|%s', current{1}, strjoin(sort(current{2}), '|'));
            if ismember(current_key, visited)
                continue;
            end
            
            visited{end+1} = current_key;
            
            % 检查是否为空估计
            if isempty(current{2})
                found_empty = true;
                break;
            end
            
            % 查找下一个状态
            for t = 1:length(Cc_a.transitions)
                trans = Cc_a.transitions{t};
                if isequal(trans{1}, current)
                    queue{end+1} = trans{3};
                end
            end
        end
        
        if found_empty
            Q_f_empty{end+1} = state;
        end
    end
end

function V_FT = compute_verifier_correct(Cc, Cc_a, Q_f_empty)
    % 计算验证器V_FT
    
    fprintf('计算验证器V_FT...\n');
    
    % 第一部分：从Cc中删除从Q_f_empty出发的转移的可达部分
    V_FT_part1.name = 'V_FT_part1';
    V_FT_part1.states = {};
    V_FT_part1.transitions = {};
    V_FT_part1.init_states = {};
    
    queue = Cc.init_states;
    visited = {};
    
    while ~isempty(queue)
        current = queue{1};
        queue(1) = [];
        
        current_key = sprintf('%s|%s', current{1}, strjoin(sort(current{2}), '|'));
        if ismember(current_key, visited)
            continue;
        end
        
        % 检查是否在Q_f_empty中
        is_in_Qf = false;
        for j = 1:length(Q_f_empty)
            if isequal(current, Q_f_empty{j})
                is_in_Qf = true;
                break;
            end
        end
        
        if ~is_in_Qf
            visited{end+1} = current_key;
            V_FT_part1.states{end+1} = current;
            
            % 如果是初始状态
            is_init = false;
            for j = 1:length(Cc.init_states)
                if isequal(current, Cc.init_states{j})
                    is_init = true;
                    break;
                end
            end
            if is_init
                V_FT_part1.init_states{end+1} = current;
            end
            
            % 添加转移
            for t = 1:length(Cc.transitions)
                trans = Cc.transitions{t};
                if isequal(trans{1}, current)
                    V_FT_part1.transitions{end+1} = trans;
                    
                    next_state = trans{3};
                    next_key = sprintf('%s|%s', next_state{1}, strjoin(sort(next_state{2}), '|'));
                    if ~ismember(next_key, visited)
                        queue{end+1} = next_state;
                    end
                end
            end
        end
    end
    
    % 第二部分：从Q_f_empty中的状态出发的可达部分
    V_FT_part2.name = 'V_FT_part2';
    V_FT_part2.states = {};
    V_FT_part2.transitions = {};
    V_FT_part2.init_states = Q_f_empty;
    
    for i = 1:length(Q_f_empty)
        state = Q_f_empty{i};
        
        queue = {state};
        visited_part2 = {};
        
        while ~isempty(queue)
            current = queue{1};
            queue(1) = [];
            
            current_key = sprintf('%s|%s', current{1}, strjoin(sort(current{2}), '|'));
            if ismember(current_key, visited_part2)
                continue;
            end
            
            visited_part2{end+1} = current_key;
            V_FT_part2.states{end+1} = current;
            
            
            for t = 1:length(Cc_a.transitions)
                trans = Cc_a.transitions{t};
                if isequal(trans{1}, current)
                    V_FT_part2.transitions{end+1} = trans;
                    
                    next_state = trans{3};
                    next_key = sprintf('%s|%s', next_state{1}, strjoin(sort(next_state{2}), '|'));
                    if ~ismember(next_key, visited_part2)
                        queue{end+1} = next_state;
                    end
                end
            end
        end
    end
    
    % 合并
    V_FT.part1 = V_FT_part1;
    V_FT.part2 = V_FT_part2;
    V_FT.name = 'V_FT';
end

function save_results_correct(G, G_prime, G_T, Obs_G_T, Cc_Obs_G_T, ...
    Obs_a_G_T, Cc_Obs_a_G_T, Q_l_T, Q_f_empty, V_FT)
    
    fprintf('保存结果到工作区...\n');
    
    assignin('base', 'G', G);
    assignin('base', 'G_prime', G_prime);
    assignin('base', 'G_T', G_T);
    assignin('base', 'Obs_G_T', Obs_G_T);
    assignin('base', 'Cc_Obs_G_T', Cc_Obs_G_T);
    assignin('base', 'Obs_a_G_T', Obs_a_G_T);
    assignin('base', 'Cc_Obs_a_G_T', Cc_Obs_a_G_T);
    assignin('base', 'Q_l_T', Q_l_T);
    assignin('base', 'Q_f_empty', Q_f_empty);
    assignin('base', 'V_FT', V_FT);
    
    fprintf('保存完成\n');
end
