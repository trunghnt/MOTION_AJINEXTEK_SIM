classdef Server < handle
%SERVER TCP endpoint (127.0.0.1) that receives AXL calls from shim/AXL.dll.
%   Wire format (one line per call, see tools/gen_shim.py):
%     request : Name tok1 tok2 ...        int/dbl -> number; ptr -> count then values; strings -> hex or '-'
%     reply   : rc out1 out2 ...          one value per element of every pointer parameter, hex for strings
    properties
        board
        srv
        port = 55200
        pending = {}      % blocking calls (AxmMovePos): struct(axisNo, e, p, n)
        connected = false
        lastError = ''
    end
    methods
        function obj = Server(board, port)
            obj.board = board;
            if nargin > 1, obj.port = port; end
            obj.srv = tcpserver('127.0.0.1', obj.port, 'ConnectionChangedFcn', @(s, ~) obj.onConn(s));
        end
        function delete(obj)
            try, delete(obj.srv); catch, end
        end
        function onConn(obj, s)
            obj.connected = s.Connected;
            if s.Connected
                configureCallback(s, 'terminator', @(s2, ~) obj.onLine(s2));
            else
                obj.pending = {};
                obj.board.onDisconnect();
            end
        end
        function onLine(obj, s)
            while s.NumBytesAvailable > 0
                try
                    line = char(readline(s));
                catch
                    return
                end
                if isempty(line), continue; end
                try
                    obj.handle(s, line);
                catch ex
                    obj.lastError = ex.message;
                    writeline(s, '1001');
                end
            end
        end
        function handle(obj, s, line)
            tok = strsplit(strtrim(line), ' ');
            name = tok{1};
            if ~isfield(obj.board.api, name)
                writeline(s, num2str(obj.board.NOT_SUPPORT)); obj.board.record(name, obj.board.NOT_SUPPORT, 3, []); return
            end
            e = obj.board.api.(name);
            p = struct(); k = 2; nIn = struct();
            for j = 1:numel(e.params)
                q = e.params{j};
                switch q.kind
                    case {'int', 'dbl'}
                        p.(q.name) = str2double(tok{k}); k = k + 1;
                    case 'ptr'
                        n = str2double(tok{k}); k = k + 1;
                        v = zeros(1, max(n, 0));
                        for m = 1:n, v(m) = str2double(tok{k}); k = k + 1; end
                        p.(q.name) = v; nIn.(q.name) = n;
                    case {'str_in', 'str_out'}
                        h = tok{k}; k = k + 1;
                        if strcmp(h, '-'), p.(q.name) = ''; else, p.(q.name) = char(hex2dec(reshape(h, 2, [])')'); end
                end
            end
            % scalar-output handlers assign scalars: pad to the requested element count after dispatch
            [rc, p] = obj.board.dispatch(name, p);
            if isfield(p, 'pending__')
                obj.pending{end + 1} = struct('axisNo', p.pending__, 'e', e, 'p', rmfield(p, 'pending__'), 'nIn', nIn);
                return
            end
            writeline(s, obj.format(rc, e, p, nIn));
        end
        function str = format(~, rc, e, p, nIn)
            parts = sprintf('%d', rc);
            for j = 1:numel(e.params)
                q = e.params{j};
                switch q.kind
                    case 'ptr'
                        n = nIn.(q.name);
                        if n > 0
                            v = p.(q.name); v = v(:)';
                            if numel(v) < n, v(end + 1:n) = 0; end
                            parts = [parts sprintf(' %.17g', v(1:n))]; %#ok<AGROW>
                        end
                    case 'str_out'
                        sv = p.(q.name);
                        if isempty(sv), parts = [parts ' -']; else, parts = [parts ' ' lower(reshape(dec2hex(double(sv), 2)', 1, []))]; end %#ok<AGROW>
                end
            end
            str = parts;
        end
        function poll(obj)
            if isempty(obj.pending) || ~obj.srv.Connected, return; end
            keep = {};
            for i = 1:numel(obj.pending)
                pe = obj.pending{i};
                if obj.board.blockDone(pe.axisNo)
                    writeline(obj.srv, obj.format(0, pe.e, pe.p, pe.nIn));
                else
                    keep{end + 1} = pe; %#ok<AGROW>
                end
            end
            obj.pending = keep;
        end
    end
end
