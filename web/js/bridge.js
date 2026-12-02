/* Bridge between this page and MATLAB (uihtml).  Falls back to a mock when opened in a plain browser. */
var Bridge = (function () {
  var host = null, handlers = {}, queue = [], mock = false;
  function dispatch(name, data) { (handlers[name] || []).forEach(function (f) { try { f(data); } catch (e) { console.error(name, e); } }); }
  var api = {
    on: function (name, fn) { (handlers[name] = handlers[name] || []).push(fn);
      if (host && !host.__bound[name]) bind(name); },
    send: function (name, data) {
      if (host) host.sendEventToMATLAB(name, data === undefined ? null : data);
      else if (mock && api.mockHandler) api.mockHandler(name, data);
      else queue.push([name, data]);
    },
    isMock: function () { return mock; },
    emit: dispatch,
    mockHandler: null
  };
  function bind(name) {
    host.__bound[name] = true;
    host.addEventListener(name, function (ev) { dispatch(name, ev.Data); });
  }
  window.setup = function (h) {          // called by uihtml
    host = h; host.__bound = {};
    Object.keys(handlers).forEach(bind);
    queue.forEach(function (q) { host.sendEventToMATLAB(q[0], q[1]); }); queue = [];
    host.sendEventToMATLAB('ready', {});
  };
  window.addEventListener('load', function () {
    setTimeout(function () { if (!host) { mock = true; api.emit('mockStart', {}); } }, 700);
  });
  return api;
})();
