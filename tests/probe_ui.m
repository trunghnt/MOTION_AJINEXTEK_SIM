root = fileparts(fileparts(mfilename('fullpath')));
f = uifigure('Position',[100 100 800 500],'Visible','on');
h = uihtml(f,'Position',[0 0 800 500],'HTMLSource',fullfile(root,'web','probe.html'),'HTMLEventReceivedFcn',@(s,e) assignin('base','probe_res',e.HTMLEventData));
t0=tic; while ~evalin('base','exist(''probe_res'',''var'')') && toc(t0)<30, pause(0.1); drawnow; end
if evalin('base','exist(''probe_res'',''var'')'), disp(evalin('base','probe_res')); else, disp('NO EVENT'); end
try, exportapp(f, fullfile(root,'build','probe.png')); disp('exported'); catch e, disp(e.message); end
close(f);
