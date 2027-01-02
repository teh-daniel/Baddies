
 
local LP_RUNNER_BUILD = "2026.12.31.05"
local __lpAt = 0

 
local GENV = (function() local ok, g = pcall(function() return getgenv() end) if ok and type(g) == "table" then return g end return {} end)()
 
 
local LPX = { st = setmetatable({}, { __mode = "k" }) }
LPX.svc = function(name)
    local s = game:GetService(name)
    if cloneref then local ok, c = pcall(cloneref, s) if ok and c then return c end end
    return s
end
local function __lpFatal(err, hostUrl, scriptId, releaseId, exName)
    local firstLine = string.match(tostring(err), "^[^\r\n]*") or ""
    local text = "LuaProtect could not start: " .. string.sub(firstLine, 1, 220) .. (__lpAt > 0 and (" (checkpoint " .. __lpAt .. ")") or "") .. " - please re-execute the script."
    pcall(warn, "[LuaProtect] " .. text)
     
     
    pcall(function()
        if type(hostUrl) ~= "string" or hostUrl == "" then return end
        local reqFn = (syn and syn.request) or request or http_request or (http and http.request)
        if type(reqFn) ~= "function" then return end
        local function q(s)
            return '"' .. tostring(s):gsub('[%c"\\]', function(c)
                if c == '"' then return '\\"' elseif c == "\\" then return "\\\\"
                else return string.format("\\u%04x", string.byte(c)) end
            end) .. '"'
        end
        local place = ""
        pcall(function() place = tostring(game.PlaceId) end)
        local detail = tostring(err) .. (__lpAt > 0 and (" [checkpoint " .. __lpAt .. "]") or "")
        local body = '{"events":[{"kind":"script_error","phase":"runner_start","message":' .. q("runner start failed: " .. string.sub(firstLine, 1, 200))
            .. ',"detail":' .. q(string.sub(detail, 1, 1200))
            .. ',"executor":' .. q(type(exName) == "string" and exName or "unknown")
            .. ',"scriptId":' .. q(type(scriptId) == "string" and scriptId or "")
            .. ',"version":' .. q(LP_RUNNER_BUILD)
            .. ',"release":' .. q(type(releaseId) == "string" and releaseId or "")
            .. ',"placeId":' .. q(place) .. "}]}"
        reqFn({ Url = hostUrl .. "/api/runner-diag", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
    end)
    pcall(function()
        local parent = nil
        if gethui then pcall(function() parent = gethui() end) end
        parent = parent or LPX.svc("CoreGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = string.format("%x", math.random(0x10000000, 0x7fffffff)) .. string.format("%x", math.random(0x1000, 0xffff))
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 30
        local box = Instance.new("TextLabel")
        box.AnchorPoint = Vector2.new(1, 1)
        box.Position = UDim2.new(1, -16, 1, -16)
        box.Size = UDim2.new(0, 340, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        box.TextColor3 = Color3.fromRGB(255, 120, 120)
        box.TextWrapped = true
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextSize = 14
        box.Font = Enum.Font.Code
        box.Text = text
        box.Parent = gui
        gui.Parent = parent
        task.delay(15, function() gui:Destroy() end)
    end)
end
local __lpOk, __lpErr = xpcall(function()
local LP_T0 = os.clock()
local LP_TIMING = false
pcall(function() LP_TIMING = getgenv and getgenv().LUAPROTECT_TIMING == true or false end)
local function safeGenv()
    if not getgenv then return nil end
    local ok, g = pcall(getgenv)
    if ok and type(g) == "table" then return g end
    return nil
end
local _FENV_USABLE = nil
local function safeFenv(level)
    if not getfenv then return nil, "sandboxed" end
    if _FENV_USABLE == false then return nil, "sandboxed" end
    local lvl = level or 1
    local ok, env = pcall(getfenv, lvl)
    if not ok then
        local msg = tostring(env):lower()
        if lvl > 1 and msg:find("invalid level", 1, true) then
            return nil, "range"
        end
        _FENV_USABLE = false
        return nil, "sandboxed"
    end
    _FENV_USABLE = true
    if type(env) == "table" then return env, "ok" end
    return nil, "ok"
end
local _lpGenv0 = safeGenv()
local LP_LS0 = loadstring or (_lpGenv0 and _lpGenv0.loadstring)
local LP_LOAD0 = load or (_lpGenv0 and _lpGenv0.load)
local LP_COMPILE = LP_LS0 or LP_LOAD0 or loadstring or load
 
 
 
 
 
local function lpCompileChunk(src, name)
    local tried, firstErr = {}, nil
    local genv = _lpGenv0
    local list = {
        LP_COMPILE, LP_LOAD0, LP_LS0,
        type(genv) == "table" and genv.loadstring or nil,
        type(genv) == "table" and genv.load or nil,
        type(loadstring) == "function" and loadstring or nil,
        type(load) == "function" and load or nil,
    }
    for i = 1, #list do
        local f = list[i]
        if type(f) == "function" and not tried[f] then
            tried[f] = true
            local ok, fn, err = pcall(f, src, name)
            if ok and type(fn) == "function" then return fn end
            local msg = ok and tostring(err or fn) or tostring(fn)
            if not firstErr then firstErr = msg end
        end
    end
    return nil, firstErr or "loadstring() is not available"
end
 
 
 
 
local function lpRunCore(src, ...)
    local fn, err = lpCompileChunk(src, "=LuaProtectCore")
    if fn then return fn(...) end
    local args = { ... }
    local firstErr = tostring(err or "loadstring() is not available")
    local hostUrl = (type(args[7]) == "string" and args[7] ~= "") and args[7] or "https://cdn.luaprotect.dev"
    local scriptId = type(args[8]) == "string" and args[8] or ""
    local exName = "unknown"
    pcall(function()
        local f = (type(identifyexecutor) == "function" and identifyexecutor)
            or (type(getexecutorname) == "function" and getexecutorname)
            or (type(getexecutor) == "function" and getexecutor)
        if not f and type(GENV) == "table" then
            for _, k in ipairs({ "identifyexecutor", "getexecutorname", "getexecutor" }) do
                if type(GENV[k]) == "function" then f = GENV[k] break end
            end
        end
        if not f then return end
        local r = f()
        if type(r) == "table" then r = r.name or r.Name or r[1] end
        if type(r) == "string" and r ~= "" then exName = r end
    end)
    pcall(function()
        local reqFn = (syn and syn.request) or request or http_request or (http and http.request)
        if not reqFn then return end
        local body
        local okJ, js = pcall(function()
            return game:GetService("HttpService"):JSONEncode({ events = { {
                kind = "script_error",
                message = "loader core failed to compile: " .. firstErr:sub(1, 240),
                detail = firstErr:sub(1, 1200),
                phase = "core_compile",
                executor = exName,
                scriptId = scriptId,
                version = LP_RUNNER_BUILD,
                placeId = tostring(game.PlaceId),
            } } })
        end)
        if okJ and type(js) == "string" then body = js end
        if not body then
            local function q(s)
                return '"' .. tostring(s):gsub('[%c"\\]', function(c)
                    if c == '"' then return '\\"' elseif c == "\\" then return "\\\\"
                    else return string.format("\\u%04x", string.byte(c)) end
                end) .. '"'
            end
            body = '{"events":[{"kind":"script_error","phase":"core_compile","message":' .. q("loader core failed to compile: " .. firstErr:sub(1, 240))
                .. ',"detail":' .. q(firstErr:sub(1, 1200)) .. ',"executor":' .. q(exName) .. ',"scriptId":' .. q(scriptId)
                .. ',"version":' .. q(LP_RUNNER_BUILD) .. '}]}'
        end
        reqFn({ Url = hostUrl .. "/api/runner-diag", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
    end)
    error("your executor " .. exName .. " could not compile the LuaProtect loader: " .. firstErr, 0)
end
 

 
 
 
 
 
 
local LP_COMPILER = { jobs = {}, alive = true, lastBeat = os.clock() }
 
 
local LP_TOP_IDENTITY
pcall(function() if getthreadidentity then LP_TOP_IDENTITY = getthreadidentity() end end)
local lpCompileOffSandbox
local function lpWrapEnv(fn, chunkName)
    if type(setfenv) ~= "function" or type(getfenv) ~= "function" then return end
    local okE, base = pcall(getfenv, fn)
    if not okE or type(base) ~= "table" then return end
    local function sub(src, name, ...)
        if type(src) == "string" and coroutine.running() ~= LP_COMPILER.thread then
            local job = lpCompileOffSandbox(src, type(name) == "string" and name ~= "" and name or chunkName)
            if job then
                if job.ok then return job.fn, job.err end
                return nil, tostring(job.fn)
            end
        end
        local orig = base.loadstring or base.load
        if orig then return orig(src, name, ...) end
        return nil, "loadstring() is not available"
    end
    local env = setmetatable({ loadstring = sub, load = sub }, {
        __index = base,
        __newindex = function(_, k, v) base[k] = v end,
    })
    pcall(setfenv, fn, env)
end
pcall(function()
    task.spawn(function()
        LP_COMPILER.thread = coroutine.running()
        while LP_COMPILER.alive do
            LP_COMPILER.lastBeat = os.clock()
            local job = table.remove(LP_COMPILER.jobs, 1)
            while job do
                job.picked = true
                if job.run then
                     
                     
                     
                    local runJob = job
                    task.spawn(function()
                        local okR, errR = xpcall(runJob.fn, runJob.handler, table.unpack(runJob.args, 1, runJob.args.n))
                        runJob.ok, runJob.err = okR, errR
                        runJob.done = true
                    end)
                else
                    local fnC, errC = lpCompileChunk(job.src, job.name)
                    local okC = type(fnC) == "function"
                    if okC then pcall(lpWrapEnv, fnC, job.name) end
                    job.ok, job.fn, job.err = okC, fnC, okC and nil or tostring(errC)
                    job.done = true
                end
                job = table.remove(LP_COMPILER.jobs, 1)
            end
            if LP_COMPILER.needed == false then LP_COMPILER.alive = false break end
            if LP_COMPILER.stale and LP_COMPILER.stale() then LP_COMPILER.alive = false break end
            task.wait()
        end
    end)
end)
 
 
 
local function lpProbeSandboxed()
    local okP, sandboxed = pcall(function()
        if getthreadidentity and type(LP_TOP_IDENTITY) == "number" then
            local okI, idNow = pcall(getthreadidentity)
            if okI and type(idNow) == "number" and idNow < LP_TOP_IDENTITY then return true end
        end
        local f = (LP_COMPILE or loadstring)("local okL = pcall(loadstring, 'return 1') return okL, __LP_FK ~= nil", "=lpprobe")
        if type(f) ~= "function" then return false end
        local okRun, okL, hasFK = pcall(f)
        if not okRun then return false end  
        if not okL then return true end  
        local ge = safeGenv()
        local published = (ge and ge.__LP_FK ~= nil) or (GENV ~= nil and GENV.__LP_FK ~= nil)
        return published and not hasFK
    end)
    return okP and sandboxed == true
end
lpCompileOffSandbox = function(src, name)
    local c = LP_COMPILER
    if c.needed == nil then
        c.needed = lpProbeSandboxed()
        if not c.needed then c.alive = false end
    end
    if not c.needed then return nil end
    if not c.alive or os.clock() - c.lastBeat > 2 then return nil end
    local job = { src = src, name = name }
    c.jobs[#c.jobs + 1] = job
    local queuedAt = os.clock()
    while not job.done do
        if not job.picked and os.clock() - queuedAt > 3 then
            for i, j in ipairs(c.jobs) do if j == job then table.remove(c.jobs, i) break end end
            return nil
        end
        if os.clock() - queuedAt > 90 then return nil end
        task.wait()
    end
    return job
end
 
 
local function lpRunOffSandbox(fn, handler, ...)
    local c = LP_COMPILER
    if not c.needed or not c.alive or os.clock() - c.lastBeat > 2 then return nil end
    local job = { run = true, fn = fn, handler = handler, args = table.pack(...) }
    c.jobs[#c.jobs + 1] = job
    local queuedAt = os.clock()
    while not job.done do
        if not job.picked and os.clock() - queuedAt > 3 then
            for i, j in ipairs(c.jobs) do if j == job then table.remove(c.jobs, i) break end end
            return nil
        end
        task.wait()
    end
    return job
end
local function closureLooksHooked(fn)
    if type(fn) ~= "function" then return false end
    local okL, isL = pcall(function() return islclosure ~= nil and islclosure(fn) end)
    if okL and isL == true then return true, "islclosure" end
    local okC, isC = pcall(function()
        if iscclosure == nil then return nil end
        return iscclosure(fn)
    end)
    if okC and isC == false then return true, "iscclosure=false" end
    return false
end
local function detectTamper()
    local flagged, reason = false, nil
    pcall(function()
        local hooked, why = closureLooksHooked(LP_COMPILE)
        if hooked then flagged, reason = true, why end
    end)
    return flagged, reason
end
 
 
 
local LP_NCC_ENFORCE = false
local lpNccReported = false
 
 
 
 
 
 
 
local function compilerIsWrapped()
    local flagged, reason = false, nil
    pcall(function()
        if iscclosure == nil then return end
        local okC, isC = pcall(iscclosure, LP_COMPILE)
        if not okC or isC ~= true then return end
        local okN, n = pcall(function() return debug and debug.info and debug.info(LP_COMPILE, "u") end)
        if okN and type(n) == "number" and n > 0 then flagged, reason = true, "ncc:nups=" .. n return end
        local okU, up = pcall(function() return debug and debug.getupvalue and (debug.getupvalue(LP_COMPILE, 1)) end)
        if okU and up ~= nil then flagged, reason = true, "ncc:getupvalue" return end
        local okG, ups = pcall(function()
            local getter = (debug and debug.getupvalues) or getupvalues
            return getter and getter(LP_COMPILE) or nil
        end)
        if okG and type(ups) == "table" and next(ups) ~= nil then flagged, reason = true, "ncc:getupvalues" end
    end)
    return flagged, reason
end
local LP_MARKS, LP_TRACE, LP_PERF_SENT = {}, {}, false
local LP_NET = { tries = 0, netMs = 0, keyMs = 0, t0 = os.clock(), trail = {}, connSeq = 0, asks = 0, askAt = 0, aliveAt = 0, redeliver = 0 }
 
 
 
function LP_NET.httpFns()
    local fns = {}
    pcall(function() fns["request"] = request end)
    pcall(function() fns["http_request"] = http_request end)
    pcall(function() fns["syn.request"] = syn and syn.request end)
    pcall(function() fns["syn.http_request"] = syn and syn.http_request end)
    pcall(function() fns["http.request"] = http and http.request end)
    pcall(function() fns["http.get"] = http and http.get end)
    pcall(function() fns["http.post"] = http and http.post end)
    pcall(function() fns["httpget"] = httpget end)
    pcall(function() fns["httpgetasync"] = httpgetasync end)
    pcall(function() fns["httppost"] = httppost end)
    pcall(function() fns["httppostasync"] = httppostasync end)
    pcall(function() fns["WebSocket.connect"] = WebSocket and WebSocket.connect end)
    pcall(function() fns["WebSocket.Connect"] = WebSocket and WebSocket.Connect end)
    pcall(function() fns["websocket.connect"] = websocket and websocket.connect end)
    pcall(function() fns["websocket.Connect"] = websocket and websocket.Connect end)
    return fns
end
 
 
 
 
 
 
function LP_NET.luaFrames(fn, ...)
    local tb
    local ran = xpcall(fn, function(e) tb = debug.traceback("", 2) return e end, ...)
    if ran or type(tb) ~= "string" then return nil end
    local n = 0
    for line in tb:gmatch("[^\n]+") do
        if not line:find("[C]", 1, true) and not line:find("Stack", 1, true) then n = n + 1 end
    end
    return n
end
function LP_NET.behaviourProbe(fn)
    if type(fn) ~= "function" or type(iscclosure) ~= "function" or not (debug and debug.traceback) then return nil end
    local okA, builtinIsC = pcall(iscclosure, math.floor)
    local okB, luaIsC = pcall(iscclosure, function() end)
    local okC, fnIsC = pcall(iscclosure, fn)
    if not (okA and builtinIsC == true and okB and luaIsC == false and okC) then return nil end
    if fnIsC ~= false then return nil end
    local control = LP_NET.luaFrames(math.floor, {})
    local got = LP_NET.luaFrames(fn, 123)
    if control and got and got > control then return "wrapper" end
    return nil
end
 
 
function LP_NET.behaviour(name, fn)
    if LP_NET.emulated then return nil end
    local seen = LP_NET.behSeen or {}
    LP_NET.behSeen = seen
    local e = seen[name]
    if e and e.fn == fn then return e.res end
    e = { fn = fn }
    seen[name] = e
    if type(fn) == "function" and task and task.spawn then
        task.spawn(function()
            local ok, res = pcall(LP_NET.behaviourProbe, fn)
            if ok then e.res = res end
        end)
    end
    return nil
end
 
 
 
function LP_NET.compileHooked()
    local probe
    pcall(function() probe = isfunctionhooked end)
    if type(probe) ~= "function" or type(LP_COMPILE) ~= "function" then return nil end
    local okControl, control = pcall(probe, math.abs)
    if not okControl or control ~= false then return nil end
    local ok, hooked = pcall(probe, LP_COMPILE)
    if ok and hooked == true then return "ncc:hooked" end
    return nil
end
 
function LP_NET.errorText(err)
    if type(err) == "table" then
        local ok, inner = pcall(function() return err.message or err.Message or err.error or err[1] end)
        if ok and inner ~= nil then err = inner end
        if type(err) == "table" then return "the script stopped with an error table instead of a message" end
    end
    local text = err == nil and "" or tostring(err)
    if not text:find("%S") then return "the script stopped with an error that has no message" end
    if text:find("^[^\n]*:%d+:%s*$") then return text .. "the script stopped with an error that has no message" end
    return text
end
 
 
function LP_NET.scriptTrace(text)
    local out = {}
    for line in (tostring(text) .. "\n"):gmatch("([^\n]*)\n") do
        if line:find("executeScriptPayload", 1, true) then break end
        if line:find("^:%d+") then line = "(code the script loaded)" .. line end
        if line:find("%S") then out[#out + 1] = line end
    end
    return table.concat(out, "\n")
end
 
 
function LP_NET.actionFor(kind)
    local acts = LP_NET.spyActs
    if type(acts) == "table" and acts[kind] ~= nil then
        local a = acts[kind]
        return (a == "stop" or a == "kick") and a or nil
    end
    return LP_NET.spyAction
end
local lpToolKind, lpToolGlobals, lpToolGuis, lpToolCode
 
 
 
LP_NET.own = { hooks = {}, words = {} }
function LP_NET.isOwn(name, fn)
    local mine = LP_NET.own.hooks[name]
    if mine == nil then return false end
     
    return mine == fn or name:sub(1, 5) == "game."
end
function LP_NET.learnWords(src)
    if type(src) ~= "string" then return end
    local words, low, left = LP_NET.own.words, src:lower(), 400
    for _, part in ipairs({ "spy", "logger", "watcher", "hydroxide", "cobalt", "ketamine", "dex" }) do
        local at = 1
        while left > 0 do
            local a, b = low:find(part, at, true)
            if not a then break end
            at = b + 1
            local isIndex = part == "dex" and low:sub(a - 2, a - 1) == "in"  
            if not isIndex then left = left - 1 end
            local before, after = low:sub(math.max(1, a - 40), a - 1), low:sub(b + 1, b + 40)
             
            for _, set in ipairs(isIndex and {} or { "[^\"'`\n]*", "[%w_]*" }) do
                local _, name = lpToolKind(before:match(set .. "$") .. part .. after:match("^" .. set), true)
                if name then words[name] = true end
            end
        end
    end
    local function has(word) return low:find(word, 1, true) ~= nil end
    if has("dex++") then words.dexplusplus = true end
    if has("outgoing") and has("incoming") then words.outgoing_incoming = true end
    if has("explorer") and has("properties") then words.explorer_window = true end
    if has("copy calling") or has("copycalling") or has("block event") or has("blockevent") then words.spy_controls = true end
end
function LP_NET.httpSpy()
    if LP_NET.spyOff and LP_NET.spyOff.http then return false, nil end
    local okG, g = pcall(safeGenv)
    for _, env in ipairs({ okG and g or false, GENV or false, GENV or false }) do
        if type(env) == "table" then
            for _, name in ipairs({ "HttpSpy", "httpspy", "HTTPSpy", "HTTPSPY", "http_spy", "HttpSpyLoaded", "HttpSpy_Loaded" }) do
                local ok, v = pcall(rawget, env, name)
                if ok and v ~= nil and lpToolKind(name, false) then return true, "http:name:" .. name end
            end
        end
    end
     
    local okTG, strongG, whyG = pcall(lpToolGlobals, "http")
    if okTG and strongG then return true, whyG end
    local okUG, strongU, whyU = pcall(lpToolGuis, "http")
    if okUG and strongU then return true, whyU end
     
    local okCG, strongC, whyC = pcall(lpToolCode, "http")
    if okCG and strongC then return true, whyC end
    local probe
    pcall(function() probe = isfunctionhooked end)
     
    if type(probe) == "function" then
        local ok, control = pcall(probe, math.abs)
        if not ok or control ~= false then probe = nil end
    else
        probe = nil
    end
    local function hooked(fn)
        if not probe or type(fn) ~= "function" then return false end
        local ok, answer = pcall(probe, fn)
        return ok and answer == true
    end
    local base = LP_NET.httpBase or {}
    LP_NET.httpBase = base
    local known, swapped, behaviour = {}, nil, nil
    for _, fn in pairs(base) do known[fn] = true end
    for name, fn in pairs(LP_NET.httpFns()) do
        if type(fn) == "function" then
            local mine = LP_NET.isOwn(name, fn)
            if mine then known[fn] = true end
            if not mine and hooked(fn) then return true, "http:hooked:" .. name end
            if not mine and not behaviour and LP_NET.behaviour(name, fn) then behaviour = name end
            if base[name] == nil then
                base[name] = fn
            elseif base[name] ~= fn and not known[fn] then
                swapped = name
            end
        end
    end
    local okH, httpGet = pcall(function() return game.HttpGet end)
    if okH and not LP_NET.isOwn("game.HttpGet", httpGet) and hooked(httpGet) then return true, "http:hooked:HttpGet" end
    local okHP, httpPost = pcall(function() return game.HttpPost end)
    if okHP and not LP_NET.isOwn("game.HttpPost", httpPost) and hooked(httpPost) then return true, "http:hooked:HttpPost" end
    local okHA, httpGetAsync = pcall(function() return game.HttpGetAsync end)
    if okHA and not LP_NET.isOwn("game.HttpGetAsync", httpGetAsync) and hooked(httpGetAsync) then return true, "http:hooked:HttpGetAsync" end
    local okHB, httpPostAsync = pcall(function() return game.HttpPostAsync end)
    if okHB and not LP_NET.isOwn("game.HttpPostAsync", httpPostAsync) and hooked(httpPostAsync) then return true, "http:hooked:HttpPostAsync" end
    local okS, httpService = pcall(function() return game:GetService("HttpService") end)
    if okS and httpService ~= nil then
        for _, field in ipairs({ "RequestAsync", "GetAsync", "PostAsync" }) do
            local okF, fn = pcall(function() return httpService[field] end)
            if okF and not LP_NET.isOwn("game.HttpService." .. field, fn) and hooked(fn) then return true, "http:hooked:HttpService." .. field end
        end
    end
    if behaviour then return false, "http:behaviour:" .. behaviour end
    if swapped then return false, "http:replaced:" .. swapped end
    return false, nil
end
 
 
function LP_NET.spyCounts(reason)
    if not reason then return false end
    if reason:sub(1, 10) == "http:name:" or reason:sub(1, 9) == "http:gui:" or reason:sub(1, 10) == "http:code:" then return true end
    if LP_NET.spyLevel == "loose" then return false end
    return reason:sub(1, 12) == "http:hooked:" or LP_NET.spyLevel == "strict"
end
 
 
 
 
 
 
local LP_TOOL_PATTERNS = {
    { "dex", "^dexv?%d*$" },
    { "dex", "^dexexplorerv?%d*$" },
    { "dex", "^dexexplorerplus$" },
    { "dex", "^dexgui$" },
    { "dex", "^darkdexv?%d*$" },
    { "dex", "^newdexv?%d*$" },
    { "dex", "^dexultimate$" },
    { "dex", "^dexplorerv?%d*$" },
    { "dex", "^dexplus$" },
    { "dex", "^dexplusplusv?%d*$" },
    { "dex", "^betterdexv?%d*$" },
    { "dex", "^dexrebootedv?%d*$" },
    { "dex", "^dexrebornv?%d*$" },
    { "dex", "^dexrewrittenv?%d*$" },
    { "dex", "^dexlegacyv?%d*$" },
    { "dex", "^dexenhancedv?%d*$" },
    { "dex", "^dexupdatedv?%d*$" },
    { "dex", "^dexnewv?%d*$" },
    { "dex", "^dexmobilev?%d*$" },
    { "dex", "^dexandroidv?%d*$" },
    { "dex", "^dexlitev?%d*$" },
    { "dex", "^dexexternalv?%d*$" },
    { "rspy", "^remotespyv?%d*$" },
    { "rspy", "^remotespyui$" },
    { "rspy", "^remotespygui$" },
    { "rspy", "^remotespyreborn$" },
    { "rspy", "^remotespynew$" },
    { "rspy", "^remotespyplus$" },
    { "rspy", "^simplespyv?%d*$" },
    { "rspy", "^simplespygui$" },
    { "rspy", "^simplespyui$" },
    { "rspy", "^simplespyexecuted$" },
    { "rspy", "^simplespyshutdown$" },
    { "rspy", "^simplespyconfig$" },
    { "rspy", "^hydroxide%w*$" },
    { "rspy", "^owlspyv?%d*$" },
    { "rspy", "^cobaltv?%d*$" },
    { "rspy", "^cobaltinitialized$" },
    { "rspy", "^cobaltspy$" },
    { "rspy", "^cobaltgui$" },
    { "rspy", "^cobaltui$" },
    { "rspy", "^cobaltloader$" },
    { "rspy", "^cobaltplugins?$" },
    { "rspy", "^ketamine%w*$" },
    { "rspy", "^cspy%w*$" },
    { "rspy", "^cherryspy%w*$" },
    { "rspy", "^utopiaspyv?%d*$" },
    { "rspy", "^spyreborn$" },
    { "rspy", "^rspyv?%d*$" },
    { "rspy", "^visualspyv?%d*$" },
    { "rspy", "^vsremotespyv?%d*$" },
    { "rspy", "^arcspyv?%d*$" },
    { "rspy", "^novaspyv?%d*$" },
    { "rspy", "^nebulaspyv?%d*$" },
    { "rspy", "^hyperspyv?%d*$" },
    { "rspy", "^atomspyv?%d*$" },
    { "rspy", "^eventspyv?%d*$" },
    { "rspy", "^signalspyv?%d*$" },
    { "rspy", "^firespyv?%d*$" },
    { "rspy", "^remoteloggerv?%d*$" },
    { "rspy", "^remotewatcherv?%d*$" },
    { "http", "^httpspy%w*$" },
    { "http", "^http%w*spy%w*$" },
    { "http", "^spyhttp%w*$" },
    { "http", "^requestspyv?%d*$" },
    { "http", "^request%w*logger%w*$" },
    { "http", "^network%w*spy%w*$" },
    { "http", "^netspyv?%d*$" },
    { "http", "^webspyv?%d*$" },
    { "http", "^websocketspyv?%d*$" },
    { "http", "^wsspyv?%d*$" },
}
 
 
lpToolKind = function(text, allowShort)
    if type(text) ~= "string" or #text == 0 or #text > 40 then return nil end
    local norm = text:lower():gsub("[^a-z0-9]", "")
    if #norm == 0 or #norm > 24 then return nil end
    if not allowShort and (norm == "dex" or norm == "rspy") then return nil end
    for _, p in ipairs(LP_TOOL_PATTERNS) do
        if norm:match(p[2]) then
            if LP_NET.own and LP_NET.own.words[norm] then return nil end  
            return p[1], norm
        end
    end
    return nil
end
 
 
 
local function lpSlicer(limit)
    local s = { spent = 0, at = os.clock() }
    s.pause = function()
        local used = os.clock() - s.at
        if used < limit or not (task and task.wait) then return false end
        s.spent = s.spent + used
        task.wait()
        s.at = os.clock()
        return true
    end
    return s
end
local function lpInstName(inst) return inst.Name end
local function lpInstKids(inst) return inst:GetChildren() end
 
 
lpToolGlobals = function(want)
    local now = os.clock()
    local cache = LP_NET.globalsCache
    if not (type(cache) == "table" and now - cache.at < 2) then
        cache = { at = now, hits = {} }
        local envs = {}
        pcall(function() envs[#envs + 1] = safeGenv() end)
        envs[#envs + 1] = GENV
        pcall(function() envs[#envs + 1] = _G end)
        pcall(function() envs[#envs + 1] = shared end)
        local hits = cache.hits
        for _, env in ipairs(envs) do
            if type(env) == "table" then
                local seen = 0
                for k in pairs(env) do
                    seen = seen + 1
                    if seen > 5000 then break end
                    local kind, name = lpToolKind(k, false)
                    if kind and not hits[kind] then hits[kind] = kind .. ":name:" .. name end
                end
            end
        end
        LP_NET.globalsCache = cache
    end
    if want then
        if cache.hits[want] then return true, cache.hits[want] end
        return false, nil
    end
    for _, kind in ipairs({ "dex", "rspy", "http" }) do
        if cache.hits[kind] then return true, cache.hits[kind] end
    end
    return false, nil
end
lpToolGuis = function(want)
    local now = os.clock()
    local scan = LP_NET.guiScan
    local ttl = LP_NET.guiTtl or 2
    if scan and scan.done and now - scan.at >= ttl then scan = nil end
    if not scan then
        local roots = {}
        local function addRoot(r, allowShort, skipRobloxGui) if r ~= nil and #roots < 8 then roots[#roots + 1] = { r, allowShort, skipRobloxGui } end end
        pcall(function() if type(gethui) == "function" then addRoot(gethui(), true) end end)
        pcall(function() if type(get_hidden_gui) == "function" then addRoot(get_hidden_gui(), true) end end)
        pcall(function() addRoot(LPX.svc("CoreGui"), true, true) end)
        pcall(function()
            local plr = LPX.svc("Players").LocalPlayer
            if plr and plr.PlayerGui then addRoot(plr.PlayerGui, false) end
        end)
        local queue = {}
        for _, r in ipairs(roots) do queue[#queue + 1] = { r[1], 0, r[2], nil, r[3] } end
        scan = { at = now, done = false, hits = {}, seenText = {}, queue = queue, head = 1, visited = 0, seenInst = {}, ignore = LP_NET.ignoreGui }
        LP_NET.guiScan = scan
    end
    if not scan.done then
        local hits, seenText = scan.hits, scan.seenText
        local function mark(kind, name)
            if not hits[kind] then hits[kind] = kind .. ":gui:" .. name end
            return hits.dex and hits.rspy and hits.http
        end
         
         
        local budget = LP_NET.guiSlice
        local deadline = budget and (os.clock() + budget) or nil
        local queue, head, visited, seenInst = scan.queue, scan.head, scan.visited, scan.seenInst
        local ignore, all = scan.ignore, scan.all
        local slicer = not budget and lpSlicer(0.006) or nil
        while head <= #queue and visited < 2500 and not all do
            if deadline and os.clock() >= deadline then break end
            if slicer and visited % 16 == 0 then slicer.pause() end
            local item = queue[head]
            head = head + 1
            local inst, depth, allowShort = item[1], item[2], item[3]
             
            if not seenInst[inst] then
                seenInst[inst] = true
                visited = visited + 1
                local guiName, cls = inst.Name, inst.ClassName
                 
                local skipTree = item[4] == true and guiName == "RobloxGui"
                 
                if not skipTree and not (ignore ~= nil and inst == ignore) then
                     
                    local isScript = cls == "CoreScript" or cls == "ModuleScript" or cls == "Script" or cls == "LocalScript"
                    if not isScript then
                        local kind, name = lpToolKind(guiName, allowShort)
                        if kind then all = mark(kind, name) end
                    end
                     
                    if not all and allowShort and not isScript and depth <= 4 then
                        if cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
                            local text = inst.Text
                            if type(text) == "string" then
                                local norm = text:lower():gsub("[^a-z0-9]", "")
                                if #norm > 0 and #norm <= 40 then
                                    seenText[norm] = true
                                    local tkind, tname = lpToolKind(text, true)
                                    if tkind then all = mark(tkind, tname) end
                                end
                            end
                        end
                    end
                     
                    local canHold = cls == nil or cls == "ScreenGui" or cls == "Frame" or cls == "ScrollingFrame" or cls == "CanvasGroup" or cls == "Folder" or cls == "ViewportFrame" or cls == "BillboardGui" or cls == "SurfaceGui" or cls == "PlayerGui" or cls == "CoreGui" or cls == "StarterGui"
                    if not all and depth < 4 and not isScript and canHold then
                        local okK, kids = pcall(lpInstKids, inst)
                        if okK and type(kids) == "table" then
                            for _, kid in ipairs(kids) do
                                if #queue < 4000 then queue[#queue + 1] = { kid, depth + 1, allowShort, (depth == 0 and item[5]) or nil } end
                            end
                        end
                    end
                end
            end
        end
        scan.head, scan.visited, scan.all = head, visited, all
        if head > #queue or visited >= 2500 or all then
             
             
            if not hits.rspy then
                if seenText["outgoing"] and seenText["incoming"] and not (LP_NET.own and LP_NET.own.words.outgoing_incoming) then hits.rspy = "rspy:gui:outgoing_incoming"
                elseif (seenText["copycalling"] or seenText["copycallingscript"] or (seenText["blockevent"] and seenText["replayevent"])) and not (LP_NET.own and LP_NET.own.words.spy_controls) then
                    hits.rspy = "rspy:gui:spy_controls"
                end
            end
             
            if not hits.dex then
                if seenText["explorer"] and seenText["properties"] and (seenText["search"] or seenText["classname"] or seenText["archivable"] or seenText["attributes"] or seenText["getdescendants"]) and not (LP_NET.own and LP_NET.own.words.explorer_window) then
                    hits.dex = "dex:gui:explorer_window"
                end
            end
             
            if not (hits.dex and hits.rspy and hits.http) then
                local okL, nilList = pcall(function() return type(getnilinstances) == "function" and getnilinstances() or nil end)
                if okL and type(nilList) == "table" then
                    local limit = #nilList
                    if limit > 2000 then limit = 2000 end
                    for i = 1, limit do
                        if hits.dex and hits.rspy and hits.http then break end
                        if slicer and i % 16 == 0 then slicer.pause() end
                        local inst = nilList[i]
                        if not (ignore ~= nil and inst == ignore) then
                            local ok, instName = pcall(lpInstName, inst)
                            if ok then
                                local kind, name = lpToolKind(instName, false)
                                if kind then mark(kind, name) end
                                 
                                if not (hits.dex and hits.rspy and hits.http) then
                                    local okC, kids = pcall(lpInstKids, inst)
                                    if okC and type(kids) == "table" then
                                        for c = 1, math.min(#kids, 40) do
                                            local okK, kidName = pcall(lpInstName, kids[c])
                                            if okK then
                                                local k2, n2 = lpToolKind(kidName, false)
                                                if k2 then mark(k2, n2) end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            scan.done = true
            scan.at = os.clock()
            scan.queue = nil
            scan.seenInst = nil
            scan.seenText = nil
        end
    end
    local hits = scan.hits
    if want then
        if hits[want] then return true, hits[want] end
        return false, nil
    end
    for _, kind in ipairs({ "dex", "rspy", "http" }) do
        if hits[kind] then return true, hits[kind] end
    end
    return false, nil
end
 
local function lpFnSource(fn)
    local ok, s = pcall(function() return debug.info(fn, "s") end)
    if ok and type(s) == "string" and s ~= "" then return s end
    return nil
end
 
 
 
local function lpCodeKinds(consts)
    local tokens, hits, plus = {}, nil, false
    for i = 1, #consts do
        if i > 200 then break end
        local c = consts[i]
        if type(c) == "string" and #c > 0 and #c <= 80 then
            local low = c:lower()
            if low:find("dex++", 1, true) then plus = true end
             
            if not low:find("^", 1, true) and not low:find("$", 1, true) then
                local norm = low:gsub("[^a-z0-9]", "")
                if #norm > 0 and #norm <= 30 then
                    tokens[norm] = true
                    if #norm >= 4 and #norm <= 24 then
                        local kind, name = lpToolKind(c, false)
                        if kind then
                            hits = hits or {}
                            if not hits[kind] then hits[kind] = kind .. ":code:" .. name end
                        end
                    end
                end
            end
        end
    end
    if plus and not (LP_NET.own and LP_NET.own.words.dexplusplus) then
        hits = hits or {}
        hits.dex = "dex:code:dexplusplus"
    end
    local function any(...)
        local list = { ... }
        for i = 1, #list do if tokens[list[i]] then return true end end
        return false
    end
    if not (hits and hits.rspy) then
        if tokens["outgoing"] and tokens["incoming"] and not (LP_NET.own and LP_NET.own.words.outgoing_incoming) then
            if any("fireserver", "invokeserver", "remoteevent", "remotefunction", "unreliableremoteevent", "remote", "spy", "remotespy") then
                hits = hits or {}
                hits.rspy = "rspy:code:outgoing_incoming"
            end
        end
    end
    if not (hits and hits.rspy) then
        if (tokens["copycallingscript"] or tokens["copycalling"] or (tokens["blockevent"] and tokens["replayevent"])) and not (LP_NET.own and LP_NET.own.words.spy_controls) then
            hits = hits or {}
            hits.rspy = "rspy:code:spy_controls"
        end
    end
    if not (hits and hits.dex) then
        if tokens["explorer"] and tokens["properties"] and any("search", "classname", "archivable", "attributes", "getdescendants") and not (LP_NET.own and LP_NET.own.words.explorer_window) then
            hits = hits or {}
            hits.dex = "dex:code:explorer_window"
        end
    end
    return hits
end
 
 
 
 
lpToolCode = function(want)
     
    if LP_NET.emulated then return false, nil end
    if type(getgc) ~= "function" or type(getconstants) ~= "function" or type(iscclosure) ~= "function" then return false, nil end
    if type(isexecutorclosure) ~= "function" or type(debug) ~= "table" or type(debug.info) ~= "function" then return false, nil end
    local now = os.clock()
    local scan = LP_NET.gcScan
    local ttl = LP_NET.gcTtl or 3
    if scan and scan.done and now - scan.at >= ttl then scan = nil end
    if not scan then
        local selfSrc = LP_NET.gcSelfSrc
        if selfSrc == nil then
            selfSrc = lpFnSource(lpToolCode) or false
            LP_NET.gcSelfSrc = selfSrc
        end
        scan = { done = true, at = now, hits = {}, selfSrc = selfSrc }
        LP_NET.gcScan = scan
        if selfSrc then
            local okG, gc = pcall(getgc)
            if okG and type(gc) == "table" then
                scan = { done = false, at = now, hits = {}, selfSrc = selfSrc, list = gc, i = 1, n = #gc, scanned = 0, missing = 3 }
                LP_NET.gcScan = scan
            end
        end
    end
    if not scan.done then
         
         
        local budget = LP_NET.gcSlice
        local deadline = budget and (os.clock() + budget) or nil
        local gc, i, n = scan.list, scan.i, scan.n
        local slicer = not budget and lpSlicer(0.008) or nil
        while i <= n do
             
            if slicer and (scan.fresh or i % 256 == 0) then
                scan.fresh = false
                slicer.pause()
                 
                if slicer.spent > 0.6 then
                    LP_NET.gcTtl = 280
                    scan.missing = 0
                end
            end
            if scan.scanned >= 12000 or scan.missing == 0 then break end
            if deadline and os.clock() >= deadline then break end
            local fn = gc[i]
            i = i + 1
            if type(fn) == "function" then
                local okC, isC = pcall(iscclosure, fn)
                if okC and isC == false then
                    local okE, ex = pcall(isexecutorclosure, fn)
                    if okE and ex == true then
                        local src = lpFnSource(fn)
                        if src and src ~= scan.selfSrc then
                            scan.scanned = scan.scanned + 1
                            scan.fresh = true
                            local okK, consts = pcall(getconstants, fn)
                            if okK and type(consts) == "table" and #consts > 0 then
                                local h = lpCodeKinds(consts)
                                if h then
                                    for k, v in pairs(h) do
                                        if not scan.hits[k] then scan.hits[k] = v scan.missing = scan.missing - 1 end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        scan.i = i
        if i > n or scan.scanned >= 12000 or scan.missing == 0 then
            scan.done = true
            scan.at = os.clock()
            scan.list = nil
        end
    end
    local hits = scan.hits
    if want then
        if hits[want] then return true, hits[want] end
        return false, nil
    end
    for _, kind in ipairs({ "dex", "rspy", "http" }) do
        if hits[kind] then return true, hits[kind] end
    end
    return false, nil
end
 
 
local function lpUpvalues(fn)
    local n
    pcall(function()
        if type(debug) == "table" and type(debug.info) == "function" then
            local c = debug.info(fn, "u")
            if type(c) == "number" and c > 0 then n = c end
        end
    end)
    if not n then
        pcall(function()
            if type(debug) == "table" and type(debug.getupvalue) == "function" and debug.getupvalue(fn, 1) ~= nil then n = 1 end
        end)
    end
    if not n then
        pcall(function()
            local getter = (type(debug) == "table" and debug.getupvalues) or getupvalues
            if type(getter) == "function" then
                local ups = getter(fn)
                if type(ups) == "table" then for _ in pairs(ups) do n = 1 break end end
            end
        end)
    end
    return n
end
 
 
local function lpMetaSig(fn)
    local function trusted(check, yesCtrl, noCtrl)
        if type(check) ~= "function" then return false end
        local okA, a = pcall(check, math.abs)
        local okB, b = pcall(check, function() end)
        return okA and a == yesCtrl and okB and b == noCtrl
    end
     
    if trusted(isfunctionhooked, false, false) then
        local ok, v = pcall(isfunctionhooked, fn)
        if ok and v == true then return "_hooked", true end
    end
    if trusted(isnewcclosure, false, false) then
        local ok, v = pcall(isnewcclosure, fn)
        if ok and v == true then return "_ncc", false end
    end
    if trusted(checkclosure, false, true) then
        local ok, v = pcall(checkclosure, fn)
        if ok and v == true then return "_ncc", false end
    end
    if trusted(iscclosure, true, false) then
        local ok, v = pcall(iscclosure, fn)
        if ok and v == false then return "_lua", false end
    end
    if trusted(islclosure, false, true) then
        local ok, v = pcall(islclosure, fn)
        if ok and v == true then return "_lua", false end
    end
    if type(iscclosure) == "function" then
        local ok, isC = pcall(iscclosure, fn)
        if ok and isC == true and not lpUpvalues(math.abs) and lpUpvalues(fn) then return "_ncc", false end
    end
    return nil, false
end
 
 
 
local function lpMetaHook()
    if type(getrawmetatable) ~= "function" then return false, nil end
    local okM, mt = pcall(getrawmetatable, game)
    if not okM or type(mt) ~= "table" then return false, nil end
    local base = LP_NET.metaBase
    local first = base == nil
    if first then base = {} end
    local changed, weakHint, strongHint
    for _, key in ipairs({ "__namecall", "__index", "__newindex" }) do
        local keyName = key:sub(3)
        local okF, fn = pcall(rawget, mt, key)
        local isFn = okF and type(fn) == "function"
        if isFn and not first and LP_NET.isOwn("meta:" .. keyName, fn) then base[key] = fn end
        local stored = base[key]
        if first then
            base[key] = isFn and fn or false
        elseif isFn ~= (type(stored) == "function") or (isFn and stored ~= fn) then
            if not changed then changed = "rspy:meta:" .. keyName .. "_changed" end
        end
        if isFn and not LP_NET.isOwn("meta:" .. keyName, fn) then
            local sig, live = lpMetaSig(fn)
            if sig then
                 
                 
                if sig == "_hooked" and live then
                    if not strongHint then strongHint = "rspy:meta:" .. keyName .. "_hooked" end
                else
                    local weakSig = sig == "_hooked" and "_ncc" or sig
                    if not weakHint then weakHint = "rspy:meta:" .. keyName .. weakSig end
                     
                     
                     
                    if keyName ~= "namecall" and not strongHint and not LP_NET.emulated then
                        strongHint = "rspy:meta:" .. keyName .. "_hooked"
                    end
                end
            end
        end
    end
    LP_NET.metaBase = base
    if changed then return true, changed end
     
     
    if strongHint then return true, strongHint end
    if weakHint then return false, weakHint end
    return false, nil
end
 
 
function LP_NET.hookState()
    local state = {}
    local function add(name, fn)
        if type(fn) == "function" then state[name] = { fn = fn, sig = lpMetaSig(fn) } end
    end
    for name, fn in pairs(LP_NET.httpFns()) do add(name, fn) end
    for _, name in ipairs({ "HttpGet", "HttpPost", "HttpGetAsync", "HttpPostAsync" }) do
        pcall(function() add("game." .. name, game[name]) end)
    end
    for _, name in ipairs({ "RequestAsync", "GetAsync", "PostAsync" }) do
        pcall(function() add("game.HttpService." .. name, game:GetService("HttpService")[name]) end)
    end
    pcall(function()
        local mt = getrawmetatable(game)
        for _, name in ipairs({ "namecall", "index", "newindex" }) do add("meta:" .. name, rawget(mt, "__" .. name)) end
    end)
    return state
end
function LP_NET.learnHooks(before)
    for name, now in pairs(LP_NET.hookState()) do
        local was = before[name]
        local swapped = was ~= nil and was.fn ~= now.fn and name:sub(1, 5) ~= "game."
        local hooked = now.sig ~= nil and (was == nil or was.sig ~= now.sig)
        if swapped or hooked then LP_NET.own.hooks[name] = now.fn end
    end
end
function LP_NET.toolSpy()
    local off = LP_NET.spyOff or {}
    local function scan(want)
        local ok, strong, reason = pcall(lpToolGlobals, want)
        if ok and strong then return true, reason end
        ok, strong, reason = pcall(lpToolGuis, want)
        if ok and strong then return true, reason end
        ok, strong, reason = pcall(lpToolCode, want)
        if ok and strong then return true, reason end
        return false, nil
    end
    if not off.dex then
        local strong, reason = scan("dex")
        if strong then return true, reason end
    end
    if not off.remote then
        local strong, reason = scan("rspy")
        if strong then return true, reason end
        local okM, strongM, reasonM = pcall(lpMetaHook)
        if okM and reasonM then
            if strongM then return true, reasonM end
            return false, reasonM
        end
    end
    return false, nil
end
 
 
 
function LP_NET.toolCounts(reason)
    if not reason then return false end
    if reason:sub(1, 4) ~= "dex:" and reason:sub(1, 5) ~= "rspy:" then return false end
    if reason:find(":meta:", 1, true) then
        if reason:sub(-8) == "_changed" or reason:sub(-7) == "_hooked" then return LP_NET.spyLevel ~= "loose" end
        return LP_NET.spyLevel == "strict"
    end
    return true
end
 
 
function LP_NET.note(what)
    local t = LP_NET.trail
    t[#t + 1] = "+" .. tostring(math.floor(os.clock() - LP_NET.t0)) .. "s " .. tostring(what):gsub("%s+", " "):sub(1, 160)
    if #t > 8 then table.remove(t, 1) end
end
local LP_DEC = { ms = 0, main = LP_NET.learnWords }
LP_DEC.gc = function()
    pcall(task.spawn, function()
        for _ = 1, 40 do
            local ok, done = pcall(collectgarbage, "step", 64)
            if not ok or done then break end
            task.wait()
        end
    end)
end
local function lpMark(label)
    local ms = (os.clock() - LP_T0) * 1000
    if LP_MARKS[label] == nil then LP_MARKS[label] = ms end
    if #LP_TRACE < 24 then LP_TRACE[#LP_TRACE + 1] = { label, ms } end
    if LP_TIMING then
        local kb = 0
        pcall(function() kb = collectgarbage("count") end)
        local line = string.format("[LuaProtect] %-20s %8.1f ms  heap %7.1f MB", label, ms, kb / 1024)
        print(line)
        pcall(function()
            if not appendfile then return end
            if isfile and not isfile("luaprotect-timing.txt") and writefile then writefile("luaprotect-timing.txt", "") end
             
            if label == "setup 1" and readfile and writefile then
                local okRead, body = pcall(readfile, "luaprotect-timing.txt")
                if okRead and type(body) == "string" and #body > 131072 then writefile("luaprotect-timing.txt", "") end
            end
            appendfile("luaprotect-timing.txt", line .. "\n")
        end)
    end
end

local LP_FRAMES = { base = {}, n = 0, last = os.clock(), win = nil, conn = nil }
pcall(function()
    LP_FRAMES.conn = LPX.svc("RunService").Heartbeat:Connect(function()
        local now = os.clock()
        local dt = (now - LP_FRAMES.last) * 1000
        LP_FRAMES.last = now
        local win = LP_FRAMES.win
        if win then return win(dt, now) end
        local b = math.min(100, math.floor(dt / 2))
        LP_FRAMES.base[b] = (LP_FRAMES.base[b] or 0) + 1
        LP_FRAMES.n = LP_FRAMES.n + 1
    end)
    task.delay(180, function()
        if not LP_FRAMES.win and LP_FRAMES.conn then LP_FRAMES.conn:Disconnect() end
    end)
end)

lpMark("setup 1")
local HttpService  = LPX.svc("HttpService")
local jsonEncodeMethod = HttpService.JSONEncode
local function encodeJSON(data)
    if type(jsonEncodeMethod) == "function" then
        return jsonEncodeMethod(HttpService, data)
    end
    return HttpService:JSONEncode(data)
end
local TweenService = LPX.svc("TweenService")
local CoreGui      = LPX.svc("CoreGui")
local Players      = LPX.svc("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local deadline = os.clock() + 30
    while not Players.LocalPlayer and os.clock() < deadline do
        task.wait(0.1)
    end
    LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then
        error("Player did not become available within 30 seconds. Wait for the game to load and try again.", 0)
    end
end
local username = LocalPlayer.Name
local userId   = LocalPlayer.UserId
local placeId  = game.PlaceId
local jobId    = game.JobId
local gameId   = game.GameId
local _CFG = {}
pcall(function()
    _CFG = (typeof(_LP_CONFIG) == "table" and _LP_CONFIG)
        or (typeof(_LP_RUNNER_CONFIG) == "table" and _LP_RUNNER_CONFIG)
        or (typeof(getgenv) == "function" and getgenv()._LP_RUNNER_CONFIG)
        or (typeof(shared) == "table" and shared._LP_RUNNER_CONFIG)
        or (typeof(_G) == "table" and _G._LP_RUNNER_CONFIG)
        or (typeof(getrenv) == "function" and getrenv()._LP_RUNNER_CONFIG)
        or {}
end)
pcall(function() if typeof(getgenv) == "function" then getgenv()._LP_RUNNER_CONFIG = nil end end)
pcall(function() if typeof(shared) == "table" then shared._LP_RUNNER_CONFIG = nil end end)
pcall(function() if typeof(_G) == "table" then _G._LP_RUNNER_CONFIG = nil end end)

local function cfgv(name, ph)
    local marker = "{{" .. name .. "}}"
    local v = _CFG[name]
    if v ~= nil and v ~= "" and v ~= marker then return tostring(v) end
    if ph ~= nil and ph ~= "" and ph ~= marker then return ph end
    return nil
end
local HOST_URL = cfgv("HOST_URL", "{{HOST_URL}}") or "https://cdn.luaprotect.dev"
local WS_URL = cfgv("WS_URL", "{{WS_URL}}") or "wss://cdn.luaprotect.dev/ws"
local WS_HOSTS, wsHostIndex, WS_SCHEME = {}, 1, "wss"
do
    local scheme, primary = WS_URL:match("^(wss?)://([^/:]+)")
    if scheme and primary and primary:match("%.luaprotect%.dev$") and not primary:find("staging", 1, true) then
        WS_SCHEME = scheme
        WS_HOSTS[1] = primary
         
        for _, h in ipairs({ "cdn.luaprotect.dev" }) do
            if h ~= primary then WS_HOSTS[#WS_HOSTS + 1] = h end
        end
    end
end
local function rotateWsHost()
    if #WS_HOSTS < 2 then return end
    wsHostIndex = wsHostIndex % #WS_HOSTS + 1
    WS_URL = WS_SCHEME .. "://" .. WS_HOSTS[wsHostIndex] .. "/ws"
end
 
 
 
 
 
local function rotateApiHost()
    if #WS_HOSTS < 2 then return end
    if not HOST_URL:match("^https://[%w%.%-]+%.luaprotect%.dev$") or HOST_URL:find("staging", 1, true) then return end
    rotateWsHost()
    HOST_URL = "https://" .. WS_HOSTS[wsHostIndex]
end
local SCRIPT_ID = cfgv("SCRIPT_ID", "{{SCRIPT_ID}}") or ""
local SCRIPT_NAME = cfgv("SCRIPT_NAME", "{{SCRIPT_NAME}}") or ""
local IS_TELEPORT_RECONNECT = ((_CFG.CONTINUOUS_RECONNECT ~= nil and _CFG.CONTINUOUS_RECONNECT ~= "") and _CFG.CONTINUOUS_RECONNECT or "{{CONTINUOUS_RECONNECT}}") == "1"
local HANDOFF_RUNNER_ID = cfgv("HANDOFF_RUNNER_ID", "{{HANDOFF_RUNNER_ID}}") or ""
local HANDOFF_KEY = cfgv("HANDOFF_KEY", "{{HANDOFF_KEY}}") or ""
local HANDOFF_RUN_ID = cfgv("HANDOFF_RUN_ID", "{{HANDOFF_RUN_ID}}") or ""
local HANDOFF_SESSION_ID = cfgv("HANDOFF_SESSION_ID", "{{HANDOFF_SESSION_ID}}") or ""
local SECRET_KEY = cfgv("RUNNER_KEY", "{{RUNNER_KEY}}") or ""
local RUNNER_ID = cfgv("RUNNER_ID", "{{RUNNER_ID}}") or ""
local KEY_FLOW_URL = cfgv("KEY_FLOW_URL", "{{KEY_FLOW_URL}}") or ""
local DISCORD_INVITE = cfgv("DISCORD_INVITE", "{{DISCORD_INVITE}}") or ""
local BAD_KEY_INVITE = cfgv("BAD_KEY_INVITE", "{{BAD_KEY_INVITE}}") ~= "0"
local label       = (SCRIPT_NAME ~= "" and SCRIPT_NAME ~= "{{SCRIPT_NAME}}") and SCRIPT_NAME or "Luaprotect"
local function getGuiParent()
    local parentGui = nil
    if gethui then
        pcall(function()
            local hui = gethui()
            if hui and hui.FindFirstChild then parentGui = hui end
        end)
    end
    if not parentGui then
        pcall(function()
            if CoreGui and CoreGui.FindFirstChild then parentGui = CoreGui end
        end)
    end
    if not parentGui then
        pcall(function()
            if LocalPlayer and LocalPlayer.FindFirstChild then
                parentGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            end
        end)
    end
    return parentGui or CoreGui
end

 
 
local LPN
do
    local map
    pcall(function()
        if getgenv then
            local g = getgenv()
            g.__lpn = g.__lpn or {}
            map = g.__lpn
        end
    end)
    map = map or {}
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    LPN = function(name)
        local n = map[name]
        if not n then
            local t = {}
            for i = 1, math.random(9, 14) do
                local k = math.random(1, #chars)
                t[i] = string.sub(chars, k, k)
            end
            n = table.concat(t)
            map[name] = n
        end
        return n
    end
end

local function cleanupExistingGui(name)
    name = LPN(name)
    pcall(function()
        local parents = {}
        if CoreGui then table.insert(parents, CoreGui) end
        if LocalPlayer then
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then table.insert(parents, pg) end
        end
        if gethui then
            pcall(function()
                local hui = gethui()
                if hui and hui ~= CoreGui then table.insert(parents, hui) end
            end)
        end
        for _, p in ipairs(parents) do
            local found = p:FindFirstChild(name)
            while found do
                found:Destroy()
                found = p:FindFirstChild(name)
            end
        end
    end)
end

cleanupExistingGui("LuaProtectKeyUI")
cleanupExistingGui("LuaProtectDiscordLink")
cleanupExistingGui("LuaProtectAnnouncementGui")
cleanupExistingGui("LuaProtectConsoleNotifications")
cleanupExistingGui("LuaProtectOwnerChat")
cleanupExistingGui("LuaProtectChatLauncher")

 
 
local function applySafeInsets(gui)
    if not gui then return end
    pcall(function()
        if Enum.ScreenInsets and Enum.ScreenInsets.DeviceSafeInsets then
            gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
             
             
            gui.IgnoreGuiInset = false
        else
            gui.IgnoreGuiInset = true  
        end
    end)
end

 
 
 
 
 
local function liftAboveKeyboard(card, field, restPosition)
    if not card or not field then return end
    local uis
    pcall(function() uis = LPX.svc("UserInputService") end)
    if not uis or not uis.TouchEnabled then return end

     
     
    local function liftedPosition()
        local viewportY = 0
        pcall(function()
            local camera = workspace.CurrentCamera
            if camera then viewportY = camera.ViewportSize.Y end
        end)
        if viewportY <= 0 then
            return UDim2.new(restPosition.X.Scale, restPosition.X.Offset, 0.32, 0)
        end
        local safeTop = 0
        pcall(function() safeTop = LPX.svc("GuiService"):GetGuiInset().Y end)
        local cardHeight, anchorY = 0, 0
        pcall(function()
            cardHeight = card.AbsoluteSize.Y
            anchorY = card.AnchorPoint.Y
        end)
        local y = 0.32 * viewportY
        local lowest = safeTop + 8 + anchorY * cardHeight
        if y < lowest then y = lowest end
        y = math.min(y, viewportY - 8)
        return UDim2.new(restPosition.X.Scale, restPosition.X.Offset, 0, math.floor(y))
    end

    local function move(to)
        pcall(function()
            TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = to }):Play()
        end)
    end
    field.Focused:Connect(function() move(liftedPosition()) end)
    field.FocusLost:Connect(function() move(restPosition) end)
end
local UIK  
local announcementSerial = 0
local BQ = {}  
local BP = {}  
local CHAT = { seen = {}, open = false }
local Feedback
 
 
 
local LPS = { pending = {}, subs = {}, seq = 0 }
do
    local Storage = {}
    local function decodeValue(r)
        if type(r) ~= "table" or r.value == nil then return nil end
        if r.encoding == "utf8" and type(r.contentType) == "string" and r.contentType:find("json", 1, true) then
            local ok, v = pcall(HttpService.JSONDecode, HttpService, r.value)
            if ok then return v end
        end
        return r.value
    end
    local function request(msg, timeout)
        if not LPS.send then return nil, "not connected", "NOT_CONNECTED" end
        LPS.seq = LPS.seq + 1
        local id = tostring(LPS.seq)
        msg.type = msg.type or "storage"
        msg.id = id
        local slot = { done = false }
        LPS.pending[id] = slot
        if not pcall(LPS.send, msg) then
            LPS.pending[id] = nil
            return nil, "send failed", "SEND_FAILED"
        end
        local deadline = os.clock() + (timeout or 15)
        while not slot.done and os.clock() < deadline do task.wait(0.03) end
        LPS.pending[id] = nil
        if not slot.done then return nil, "timeout", "TIMEOUT" end
        local r = slot.result
        if type(r) ~= "table" or r.ok ~= true then
            return nil, tostring(type(r) == "table" and (r.message or r.error) or "storage error"), type(r) == "table" and r.error or nil
        end
        return r
    end
    local function secureRequest(hook, payload)
        if type(hook) ~= "string" or type(payload) ~= "table" then return nil, "INVALID_PAYLOAD" end
        local result, message, err = request({ type = "secure_request", hook = hook, payload = payload })
        if not result then return nil, err or message end
        return result.status, result.data
    end
    local function args(first, ...)
        if first == Storage then return ... end
        return first, ...
    end
    function Storage.Get(...)
        local key = args(...)
        local r, err = request({ op = "get", key = tostring(key) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r), { version = r.version, contentType = r.contentType, expiresAt = r.expiresAt, encoding = r.encoding }
    end
     
     
    local Player = {}
    local function pargs(first, ...)
        if first == Player then return ... end
        return first, ...
    end
    function Player.Get(...)
        local key = pargs(...)
        local r, err = request({ op = "player_get", key = tostring(key) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r), { version = r.version, contentType = r.contentType, expiresAt = r.expiresAt }
    end
    function Player.List(...)
        local prefix = pargs(...)
        local r, err = request({ op = "player_list", prefix = prefix and tostring(prefix) or "" })
        if not r then return nil, err end
        return r.items or {}
    end
    Storage.Player = Player
     
     
    local Save = {}
    local function sargs(first, ...)
        if first == Save then return ... end
        return first, ...
    end
    function Save.Get(...)
        local name = sargs(...)
        local r, err = request({ op = "save_get", name = tostring(name) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r)
    end
    function Save.Set(...)
        local name, value = sargs(...)
        local msg = { op = "save_set", name = tostring(name) }
        local t = type(value)
        if t == "table" or t == "number" or t == "boolean" then
            msg.value = encodeJSON(value)
            msg.contentType = "application/json"
        else
            msg.value = value == nil and "" or tostring(value)
            msg.contentType = "text/plain; charset=utf-8"
        end
        local r, err = request(msg)
        if not r then return false, err end
        return true
    end
    function Save.Delete(...)
        local name = sargs(...)
        local r, err = request({ op = "save_delete", name = tostring(name) })
        if not r then return false, err end
        return r.deleted == true
    end
    function Save.List(...)
        local r, err = request({ op = "save_list" })
        if not r then return nil, err end
        return r.items or {}, { used = r.used, limit = r.limit }
    end
    Storage.Save = Save
    function Storage.List(...)
        local prefix, cursor = args(...)
        local r, err = request({ op = "list", prefix = prefix and tostring(prefix) or "", cursor = cursor })
        if not r then return nil, err end
        return r.items or {}, r.nextCursor
    end
     
     
    function Storage.Subscribe(...)
        local key, callback = args(...)
        key = key == nil and "" or tostring(key)
        if type(callback) ~= "function" then return nil, "callback must be a function" end
        local list = LPS.subs[key]
        if not list then
            list = {}
            LPS.subs[key] = list
            task.spawn(request, { op = "subscribe", key = key })
        end
        table.insert(list, callback)
        local conn = { Connected = true }
        function conn.Disconnect()
            if not conn.Connected then return end
            conn.Connected = false
            local l = LPS.subs[key]
            if not l then return end
            for i = #l, 1, -1 do if l[i] == callback then table.remove(l, i) end end
            if #l == 0 then
                LPS.subs[key] = nil
                task.spawn(request, { op = "unsubscribe", key = key })
            end
        end
        conn.disconnect = conn.Disconnect
        return conn
    end
    LPS.dispatch = function(change)
        local key = tostring(change.key or "")
        local value = decodeValue(change)
         
        if change.valueOmitted and change.op == "set" then
            local r = request({ op = "get", key = key })
            if r and r.found then value = decodeValue(r) end
        end
        local evt = { key = key, op = change.op, value = value, version = change.version, expiresAt = change.expiresAt }
        for subKey, list in pairs(LPS.subs) do
            local hit = change.op == "clear" or key == subKey or ((subKey == "" or subKey:sub(-1) == "/") and key:sub(1, #subKey) == subKey)
            if hit then
                for _, cb in ipairs(list) do task.spawn(cb, evt) end
            end
        end
    end
     
     
    LPS.resubscribe = function()
        task.wait(2 + math.random() * 10)
        for key in pairs(LPS.subs) do
            local r = request({ op = "subscribe", key = key })
            if not r then task.wait(2 + math.random() * 4); request({ op = "subscribe", key = key }) end
        end
    end
     
     
     
     
    local SESSION_DEFAULTS = {
        User = { Username = "", UserId = 0, Executions = 0, Executor = "", Fingerprint = "" },
        Key = { Valid = false, Code = "", Masked = "", Prefix = "", Note = "", Type = "", Lifetime = false, ExpiresAt = 0, TimeLeft = 0,
            CreatedAt = 0, FirstUsedAt = 0, HwidLocked = false, Uses = 0, MaxUses = 0 },
        Discord = { Linked = false, Id = "", Username = "", DisplayName = "", Invite = "" },
        Script = { Id = "", Name = "", Version = 0, Executions = 0, UniqueUsers = 0, Last24h = 0 },
        Session = { Id = "", StartedAt = 0, Transport = "" },
    }
    local sessionCache, sessionAt, sessionBusy, sessionErr = nil, 0, false, nil
    local function fetchSession(fresh)
        if sessionCache and not fresh and os.clock() - sessionAt < 30 then return sessionCache end
        if sessionBusy then
            local waited = os.clock()
            while sessionBusy and os.clock() - waited < 16 do task.wait(0.03) end
            return sessionCache
        end
        if not LPS.send then sessionErr = "not connected"; return sessionCache end
        sessionBusy = true
        local ok, perr = pcall(function()
            LPS.seq = LPS.seq + 1
            local id = tostring(LPS.seq)
            local slot = { done = false }
            LPS.pending[id] = slot
            local sent, serr = pcall(LPS.send, { type = "session", op = "info", id = id, fresh = fresh and true or nil })
            if not sent then
                sessionErr = "send failed: " .. tostring(serr)
                LPS.pending[id] = nil
                return
            end
            local deadline = os.clock() + 15
            while not slot.done and os.clock() < deadline do task.wait(0.03) end
            LPS.pending[id] = nil
            local r = slot.result
            if type(r) == "table" and r.ok == true and type(r.info) == "table" then
                sessionCache, sessionAt, sessionErr = r.info, os.clock(), nil
            elseif not slot.done then
                sessionErr = "timeout"
            else
                sessionErr = type(r) == "table" and tostring(r.error or r.message or "error") or "bad reply"
            end
        end)
        sessionBusy = false
        if not ok then sessionErr = tostring(perr) end
        return sessionCache
    end
    local function sessionSection(name)
        local defaults = SESSION_DEFAULTS[name]
        local key = string.lower(name)
        local section = {}
        return setmetatable(section, {
            __index = function(_, field)
                if field == "Refresh" then
                    return function() fetchSession(true) end
                end
                if defaults[field] == nil then return nil end
                if name == "Discord" and field == "Invite" then return DISCORD_INVITE ~= "" and DISCORD_INVITE ~= "{{DISCORD_INVITE}}" and DISCORD_INVITE or "" end
                local info = fetchSession(false)
                local data = info and info[key]
                local v = type(data) == "table" and data[field] or nil
                if name == "Key" and field == "TimeLeft" and type(data) == "table" and not data.Lifetime and type(data.ExpiresAt) == "number" then
                    return math.max(0, data.ExpiresAt - os.time())
                end
                if v == nil then return defaults[field] end
                return v
            end,
            __newindex = function() end,
            __metatable = "locked",
        })
    end
    local Session = {}
    for name in pairs(SESSION_DEFAULTS) do Session[name] = sessionSection(name) end
    LPS.session = Session
    LPS.sessionFetch = fetchSession
    LPS.expose = function()
        pcall(function()
            for _, g in ipairs({ (getgenv and getgenv()) or false, GENV or false, GENV or false }) do
                if type(g) == "table" then
                    g.LuaProtect = type(g.LuaProtect) == "table" and g.LuaProtect or {}
                    g.LPT_SECURE_REQUEST = secureRequest
                    g.LuaProtect.Storage = Storage
                    if Feedback then g.LuaProtect.Feedback = Feedback end
                    if UIK and UIK.T then
                        local t = UIK.T
                        g.LuaProtect.Theme = {
                            Background = t.bg, Text = t.text, Accent = t.branded and t.accent or nil,
                            Background2 = t.bg2, Accent2 = t.accent2,
                            Success = t.success, Warning = t.warning, Danger = t.danger,
                            Angle = t.angle, Radius = t.radius, Icon = t.icon,
                        }
                    end
                    for name, section in pairs(Session) do g.LuaProtect[name] = section end
                    g.LuaProtect.Info = function(_, fresh)
                        local info = fetchSession(fresh == true)
                        return info and table.clone and table.clone(info) or info, sessionErr
                    end
                    g.LuaProtect.Refresh = function() fetchSession(true) end
                end
            end
        end)
    end
end
local showAdminAnnouncement = (function(title, message, duration, colorHex, prefix, verified, ask, broadcastId, poll)
    duration = tonumber(duration) or 8
    BQ.onResult = nil
    BP.onResult = nil
    announcementSerial = announcementSerial + 1
    local serial = announcementSerial
    task.spawn(function()
        local parentGui = getGuiParent()
        if not parentGui then return end
        cleanupExistingGui("LuaProtectAnnouncementGui")
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = LPN("LuaProtectAnnouncementGui")
        screenGui.ResetOnSpawn = false
        applySafeInsets(screenGui)
        screenGui.DisplayOrder = 50
        pcall(function() if syn and syn.protect_gui then syn.protect_gui(screenGui) elseif protect_gui then protect_gui(screenGui) end end)
        screenGui.Parent = parentGui

        local fadeLayer = screenGui
        local layered = pcall(function()
            local group = Instance.new("CanvasGroup")
            group.Name = "AnnouncementFade"
            group.BackgroundTransparency = 1
            group.Size = UDim2.new(1, 0, 1, 0)
            group.GroupTransparency = 1
            group.Parent = screenGui
            fadeLayer = group
        end)
        layered = layered and fadeLayer ~= screenGui
        local function fadeTo(value, time)
            if layered then
                TweenService:Create(fadeLayer, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    GroupTransparency = value
                }):Play()
            end
        end

        local nameColor = Color3.fromRGB(240, 65, 65)
        if type(colorHex) == "string" and #colorHex >= 6 then
            local cleanHex = colorHex:gsub("#", "")
            local r = tonumber(cleanHex:sub(1, 2), 16)
            local g = tonumber(cleanHex:sub(3, 4), 16)
            local b = tonumber(cleanHex:sub(5, 6), 16)
            if r and g and b then
                nameColor = Color3.fromRGB(r, g, b)
            end
        end
        local PANEL = Color3.fromRGB(20, 20, 25)
        local OPTION = Color3.fromRGB(33, 33, 40)
        local OPTION_HOVER = Color3.fromRGB(45, 45, 54)
        local MUTED = Color3.fromRGB(150, 150, 162)
        local WHITE = Color3.fromRGB(244, 244, 248)
        local DANGER = Color3.fromRGB(248, 113, 113)
        local function corner(parent, radius)
            local item = Instance.new("UICorner")
            item.CornerRadius = UDim.new(0, radius)
            item.Parent = parent
            return item
        end
        local function stroke(parent, color, transparency)
            local item = Instance.new("UIStroke")
            item.Color = color
            item.Thickness = 1
            item.Transparency = transparency
            item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            item.Parent = parent
            return item
        end
        local function constrain(parent, maxWidth)
            local item = Instance.new("UISizeConstraint")
            item.MaxSize = Vector2.new(maxWidth, 2000)
            item.MinSize = Vector2.new(220, 0)
            item.Parent = parent
            return item
        end
        local function tween(gui, time, style, direction, props)
            local item = TweenService:Create(gui, TweenInfo.new(time, style, direction), props)
            item:Play()
            return item
        end
        local function serverNowMs()
            local ok, value = pcall(workspace.GetServerTimeNow, workspace)
            if ok and type(value) == "number" and value > 0 then return value * 1000 end
            return DateTime.now().UnixTimestampMillis
        end
        local function bannerStrip(name)
            local strip = Instance.new("Frame")
            strip.Name = name
            strip.AnchorPoint = Vector2.new(0.5, 0)
            strip.Position = UDim2.new(0.5, 0, 1, 0)
            strip.Size = UDim2.new(1, 0, 0, 0)
            strip.AutomaticSize = Enum.AutomaticSize.Y
            strip.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            strip.BorderSizePixel = 0
            local g = Instance.new("UIGradient")
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.25, 0.4),
                NumberSequenceKeypoint.new(0.75, 0.4),
                NumberSequenceKeypoint.new(1, 1)
            })
            g.Parent = strip
            return strip
        end

        local exitBanner  
        local function closeAnnouncement()
            announcementSerial = announcementSerial + 1
            if exitBanner then exitBanner() return end
            fadeTo(1, 0.25)
            task.delay(0.26, function()
                if screenGui then screenGui:Destroy() end
            end)
        end

        local card = Instance.new("Frame")
        card.Name = "AnnouncementCard"
        card.AnchorPoint = Vector2.new(0.5, 0)
        card.Position = UDim2.new(0.5, 0, 0, -100)
        card.Size = UDim2.new(1, 0, 0, 44)
        card.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        card.BackgroundTransparency = 0
        card.BorderSizePixel = 0
        card.Parent = fadeLayer
        local exiting = false
        exitBanner = function()
            if exiting then return end
            exiting = true
            local total = card.AbsoluteSize.Y
            for _, child in ipairs(card:GetChildren()) do
                if child:IsA("GuiObject") and (child.Name == "PollFrame" or child.Name == "AskStrip") then
                    total = total + child.AbsoluteSize.Y
                end
            end
            tween(card, 0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
                Position = UDim2.new(0.5, 0, 0, -(total + 24))
            })
            fadeTo(1, 0.35)
            local gui = screenGui
            task.delay(0.42, function() if gui then gui:Destroy() end end)
        end
        local gradient = Instance.new("UIGradient")
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0.4),
            NumberSequenceKeypoint.new(0.75, 0.4),
            NumberSequenceKeypoint.new(1, 1)
        })
        gradient.Parent = card
        local contentContainer = Instance.new("Frame")
        contentContainer.BackgroundTransparency = 1
        contentContainer.Size = UDim2.new(1, 0, 1, 0)
        contentContainer.Parent = card
        local listLayout = Instance.new("UIListLayout")
        listLayout.FillDirection = Enum.FillDirection.Horizontal
        listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Padding = UDim.new(0, 0)
        listLayout.Parent = contentContainer
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.BackgroundTransparency = 1
        nameLabel.Size = UDim2.new(0, 0, 1, 0)
        nameLabel.AutomaticSize = Enum.AutomaticSize.X
        nameLabel.Font = Enum.Font.GothamMedium
        nameLabel.TextSize = 16
        nameLabel.TextColor3 = nameColor
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.TextYAlignment = Enum.TextYAlignment.Center
        nameLabel.Text = tostring(prefix or "Luaprotect")
        nameLabel.LayoutOrder = 1
        nameLabel.Parent = contentContainer
        local nameStroke = Instance.new("UIStroke")
        nameStroke.Color = Color3.fromRGB(0, 0, 0)
        nameStroke.Thickness = 1
        nameStroke.Parent = nameLabel
        if verified then
            local preBadgeSpacer = Instance.new("Frame")
            preBadgeSpacer.Name = "PreBadgeSpacer"
            preBadgeSpacer.BackgroundTransparency = 1
            preBadgeSpacer.Size = UDim2.new(0, 5, 1, 0)
            preBadgeSpacer.LayoutOrder = 2
            preBadgeSpacer.Parent = contentContainer
            local badge = Instance.new("ImageLabel")
            badge.Name = "VerifiedBadge"
            badge.BackgroundTransparency = 1
            badge.Size = UDim2.new(0, 20, 0, 20)
            badge.Image = "rbxassetid://15859770184"
            badge.LayoutOrder = 3
            badge.Parent = contentContainer
            local badgeSpacer = Instance.new("Frame")
            badgeSpacer.Name = "BadgeSpacer"
            badgeSpacer.BackgroundTransparency = 1
            badgeSpacer.Size = UDim2.new(0, 5, 1, 0)
            badgeSpacer.LayoutOrder = 4
            badgeSpacer.Parent = contentContainer
        end
        local msgLabel = Instance.new("TextLabel")
        msgLabel.Name = "MessageLabel"
        msgLabel.BackgroundTransparency = 1
        msgLabel.Size = UDim2.new(0, 0, 1, 0)
        msgLabel.AutomaticSize = Enum.AutomaticSize.X
        msgLabel.Font = Enum.Font.GothamMedium
        msgLabel.TextSize = 16
        msgLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        msgLabel.TextXAlignment = Enum.TextXAlignment.Left
        msgLabel.TextYAlignment = Enum.TextYAlignment.Center
        msgLabel.Text = ": " .. tostring(message or "")
        msgLabel.LayoutOrder = 5
        msgLabel.Parent = contentContainer
        local msgStroke = Instance.new("UIStroke")
        msgStroke.Color = Color3.fromRGB(0, 0, 0)
        msgStroke.Thickness = 1
        msgStroke.Parent = msgLabel
        tween(card, 0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Position = UDim2.new(0.5, 0, 0, 60)
        })

        local askFrame
        local askBusy = false
        if ask and type(broadcastId) == "string" and broadcastId ~= "" then
            if CHAT.showLauncher then pcall(CHAT.showLauncher) end
            local T = UIK.T
            local askStrip = bannerStrip("AskStrip")
            askStrip.AutomaticSize = Enum.AutomaticSize.None
            askStrip.Size = UDim2.new(1, 0, 0, 52)
            askStrip.Parent = card
            askFrame = UIK.new("TextButton", {
                Name = "AskFrame", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
                Size = UDim2.new(1, -28, 0, 44), BackgroundTransparency = 1, Parent = askStrip,
            })
            constrain(askFrame, 460)
            local icon = UIK.Icon("chat", 18, Color3.fromRGB(220, 220, 226), nil, askFrame)
            icon.AnchorPoint = Vector2.new(0, 0.5); icon.Position = UDim2.new(0, 0, 0.5, 0)
            local chatTitle = UIK.Text({ text = "Chat with " .. tostring(prefix or "the owner"), size = 14, weight = "medium", color = Color3.fromRGB(255, 255, 255), wrap = false, parent = askFrame })
            chatTitle.Name = "ChatLabel"
            chatTitle.AutomaticSize = Enum.AutomaticSize.None
            chatTitle.TextTruncate = Enum.TextTruncate.AtEnd
            chatTitle.Position = UDim2.new(0, 30, 0, 5); chatTitle.Size = UDim2.new(1, -120, 0, 18)
            local chatHint = UIK.Text({ text = "Replies are kept for 7 days", size = 12, color = Color3.fromRGB(190, 190, 198), parent = askFrame })
            chatHint.Name = "ChatHint"
            chatHint.Position = UDim2.new(0, 30, 0, 24); chatHint.Size = UDim2.new(1, -120, 0, 0)
            local openBtn = UIK.Button({ text = "Open", size = "sm", iconRight = "arrowRight", parent = askFrame,
                onClick = function() if CHAT.openPanel then pcall(CHAT.openPanel, true) end end })
            openBtn.instance.AnchorPoint = Vector2.new(1, 0.5); openBtn.instance.Position = UDim2.new(1, 0, 0.5, 0)
            askFrame.MouseButton1Click:Connect(function()
                if CHAT.openPanel then pcall(CHAT.openPanel, true) end
            end)
        end

        local pollFrame, pollButtons, pollStatus, pollVoted, voteBusy, pollTimeFill, pollTimeTween
        if type(poll) == "table" and type(poll.options) == "table" and type(broadcastId) == "string" and broadcastId ~= "" then
            local options = {}
            for i = 1, math.min(#poll.options, 6) do
                local optionText = tostring(poll.options[i] or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if optionText ~= "" then table.insert(options, optionText) end
            end
            if #options >= 2 then
                pollVoted = false
                voteBusy = false
                pollFrame = bannerStrip("PollFrame")
                pollFrame.Parent = card
                local padding = Instance.new("UIPadding")
                padding.PaddingTop = UDim.new(0, 2)
                padding.PaddingBottom = UDim.new(0, 12)
                padding.PaddingLeft = UDim.new(0, 14)
                padding.PaddingRight = UDim.new(0, 14)
                padding.Parent = pollFrame
                local layout = Instance.new("UIListLayout")
                layout.FillDirection = Enum.FillDirection.Vertical
                layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                layout.SortOrder = Enum.SortOrder.LayoutOrder
                layout.Padding = UDim.new(0, 6)
                layout.Parent = pollFrame
                local function narrow(o) constrain(o, 420) end
                local header = Instance.new("Frame")
                header.Name = "PollHeader"
                header.BackgroundTransparency = 1
                header.Size = UDim2.new(1, 0, 0, 16)
                header.LayoutOrder = 1
                header.Parent = pollFrame
                narrow(header)
                local pollTag = Instance.new("TextLabel")
                pollTag.Name = "PollTag"
                pollTag.BackgroundTransparency = 1
                pollTag.Size = UDim2.new(0, 0, 1, 0)
                pollTag.AutomaticSize = Enum.AutomaticSize.X
                pollTag.FontFace = UIK.F.medium
                pollTag.TextSize = 12
                pollTag.TextColor3 = nameColor
                pollTag.TextXAlignment = Enum.TextXAlignment.Left
                pollTag.Text = ""
                pollTag.Visible = false
                pollTag.Parent = header
                local pollClock = Instance.new("TextLabel")
                pollClock.Name = "PollClock"
                pollClock.BackgroundTransparency = 1
                pollClock.AnchorPoint = Vector2.new(1, 0.5)
                pollClock.Position = UDim2.new(1, 0, 0.5, 0)
                pollClock.Size = UDim2.new(0, 56, 1, 0)
                pollClock.FontFace = UIK.F.regular
                pollClock.TextSize = 12
                pollClock.TextColor3 = Color3.fromRGB(214, 214, 220)
                pollClock.TextXAlignment = Enum.TextXAlignment.Right
                pollClock.Text = "Vote now"
                pollClock.Parent = header
                local pollQuestion = Instance.new("TextLabel")
                pollQuestion.Name = "PollQuestion"
                pollQuestion.BackgroundTransparency = 1
                pollQuestion.Size = UDim2.new(1, 0, 0, 0)
                pollQuestion.AutomaticSize = Enum.AutomaticSize.Y
                pollQuestion.FontFace = UIK.F.regular
                pollQuestion.TextSize = 15
                pollQuestion.TextWrapped = true
                pollQuestion.TextXAlignment = Enum.TextXAlignment.Left
                pollQuestion.TextColor3 = UIK.T.text
                pollQuestion.Text = tostring(message or "")
                pollQuestion.LayoutOrder = 2
                pollQuestion.Visible = false  
                pollQuestion.Parent = pollFrame
                local timeTrack = Instance.new("Frame")
                timeTrack.Name = "PollTimeTrack"
                timeTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                timeTrack.BackgroundTransparency = 0.82
                timeTrack.BorderSizePixel = 0
                timeTrack.AnchorPoint = Vector2.new(0, 0.5)
                timeTrack.Position = UDim2.new(0, 0, 0.5, 0)
                timeTrack.Size = UDim2.new(1, -68, 0, 3)
                timeTrack.Parent = header
                corner(timeTrack, 2)
                pollTimeFill = Instance.new("Frame")
                pollTimeFill.Name = "PollTimeFill"
                pollTimeFill.BackgroundColor3 = nameColor
                pollTimeFill.BackgroundTransparency = 0.35
                pollTimeFill.BorderSizePixel = 0
                pollTimeFill.Size = UDim2.new(1, 0, 1, 0)
                pollTimeFill.Parent = timeTrack
                corner(pollTimeFill, 2)
                pollButtons = {}
                local optionRows = {}
                for i = 1, #options do
                    local btn = Instance.new("TextButton")
                    btn.Name = "PollOption" .. tostring(i)
                    btn.Size = UDim2.new(1, 0, 0, 40)
                    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    btn.BackgroundTransparency = 1
                    btn.BorderSizePixel = 0
                    btn.AutoButtonColor = false
                    btn.Text = ""
                    btn.LayoutOrder = 4 + i
                    btn.Parent = pollFrame
                    narrow(btn)
                    corner(btn, 8)
                    local btnStroke = UIK.stroke(btn, Color3.fromRGB(255, 255, 255), 0.88)
                    local fill = Instance.new("Frame")
                    fill.Name = "Fill"
                    fill.BackgroundColor3 = nameColor
                    fill.BackgroundTransparency = 0.8
                    fill.BorderSizePixel = 0
                    fill.Size = UDim2.new(0, 0, 1, 0)
                    fill.Parent = btn
                    corner(fill, 8)
                    local label = Instance.new("TextLabel")
                    label.Name = "Label"
                    label.BackgroundTransparency = 1
                    label.Position = UDim2.new(0, 12, 0, 0)
                    label.Size = UDim2.new(1, -70, 1, 0)
                    label.FontFace = UIK.F.regular
                    label.TextSize = 14
                    label.TextColor3 = Color3.fromRGB(255, 255, 255)
                    label.TextTransparency = 1
                    label.TextXAlignment = Enum.TextXAlignment.Left
                    label.TextTruncate = Enum.TextTruncate.AtEnd
                    label.Text = options[i]
                    label.Parent = btn
                    local count = Instance.new("TextLabel")
                    count.Name = "Count"
                    count.AnchorPoint = Vector2.new(1, 0.5)
                    count.Position = UDim2.new(1, -12, 0.5, 0)
                    count.Size = UDim2.new(0, 54, 1, 0)
                    count.BackgroundTransparency = 1
                    count.FontFace = UIK.F.regular
                    count.TextSize = 12
                    count.TextColor3 = Color3.fromRGB(214, 214, 220)
                    count.TextXAlignment = Enum.TextXAlignment.Right
                    count.Text = ""
                    count.Parent = btn
                    optionRows[i] = { button = btn, fill = fill, label = label, count = count, stroke = btnStroke }
                    pollButtons[i] = btn
                    task.delay(0.05 * i, function()
                        if announcementSerial ~= serial then return end
                        tween(btn, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.9
                        })
                        tween(label, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            TextTransparency = 0
                        })
                    end)
                    btn.MouseEnter:Connect(function()
                        if pollVoted or voteBusy then return end
                        tween(btn, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.82
                        })
                    end)
                    btn.MouseLeave:Connect(function()
                        if pollVoted or voteBusy then return end
                        tween(btn, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.9
                        })
                    end)
                    btn.MouseButton1Click:Connect(function()
                        if pollVoted or voteBusy then return end
                        voteBusy = true
                        pollStatus.Text = "Sending"
                        pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                        for j = 1, #pollButtons do pollButtons[j].Active = false end
                        if not pcall(BP.send, broadcastId, i - 1) then
                            voteBusy = false
                            pollStatus.Text = "Could not send"
                            pollStatus.TextColor3 = DANGER
                            for j = 1, #pollButtons do pollButtons[j].Active = true end
                        end
                    end)
                end
                pollStatus = Instance.new("TextLabel")
                pollStatus.Name = "PollStatus"
                pollStatus.BackgroundTransparency = 1
                pollStatus.Size = UDim2.new(1, 0, 0, 16)
                pollStatus.FontFace = UIK.F.regular
                pollStatus.TextSize = 11
                pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                pollStatus.TextXAlignment = Enum.TextXAlignment.Left
                pollStatus.Text = "One vote per player"
                pollStatus.LayoutOrder = 5 + #options
                pollStatus.TextXAlignment = Enum.TextXAlignment.Center
                pollStatus.Parent = pollFrame
                narrow(pollStatus)
                local function paintVote(chosen, counts, total)
                    total = tonumber(total) or 0
                    pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                    for i = 1, #optionRows do
                        local row = optionRows[i]
                        local count = 0
                        if type(counts) == "table" then count = tonumber(counts[i]) or 0 end
                        local pct = 0
                        if total > 0 then pct = math.floor(count / total * 100 + 0.5) end
                        row.button.Active = false
                        row.button.AutoButtonColor = false
                        row.count.Text = total > 0 and (tostring(count) .. ", " .. tostring(pct) .. "%") or ""
                        if row.pct ~= pct then
                            row.pct = pct
                            tween(row.fill, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                                Size = UDim2.new(pct / 100, 0, 1, 0)
                            })
                        end
                        if i - 1 == chosen then
                            row.button.BackgroundColor3 = nameColor
                            row.button.BackgroundTransparency = 0.68
                            row.stroke.Color = nameColor; row.stroke.Transparency = 0.2
                            row.label.TextColor3 = Color3.fromRGB(255, 255, 255)
                            row.count.TextColor3 = Color3.fromRGB(255, 255, 255)
                        else
                            row.stroke.Transparency = 0.4
                            row.label.TextColor3 = Color3.fromRGB(214, 214, 220)
                            row.count.TextColor3 = Color3.fromRGB(214, 214, 220)
                        end
                    end
                    pollStatus.Text = total > 0 and (tostring(total) .. (total == 1 and " vote" or " votes")) or "Vote counted"
                end
                BP.onResult = function(ok, msg, chosenOption, counts, total)
                    if announcementSerial ~= serial or not pollFrame or not pollFrame.Parent then return end
                    voteBusy = false
                    if ok or type(counts) == "table" then
                        pollVoted = true
                        if pollTimeTween then
                            pollTimeTween:Cancel()
                            pollTimeTween = nil
                        end
                        paintVote(tonumber(chosenOption) or -1, counts, total)
                        if not ok and msg then pollStatus.Text = tostring(msg) end
                        task.delay(5, function()
                            if announcementSerial ~= serial or not pollFrame or not pollFrame.Parent then return end
                            closeAnnouncement()
                        end)
                    else
                        pollStatus.Text = tostring(msg or "Could not vote")
                        pollStatus.TextColor3 = DANGER
                        for i = 1, #pollButtons do pollButtons[i].Active = true end
                    end
                end
                local untilMs = type(poll) == "table" and tonumber(poll["until"]) or 0
                local startMs = serverNowMs()
                if not untilMs or untilMs <= 0 then
                    untilMs = startMs + duration * 1000
                end
                local remainingSeconds = math.max(0, (untilMs - startMs) / 1000)
                if pollTimeFill then
                    if remainingSeconds > 0 then
                        pollTimeTween = TweenService:Create(
                            pollTimeFill,
                            TweenInfo.new(remainingSeconds, Enum.EasingStyle.Linear),
                            { Size = UDim2.new(0, 0, 1, 0) }
                        )
                        pollTimeTween:Play()
                    else
                        pollTimeFill.Size = UDim2.new(0, 0, 1, 0)
                    end
                end
                task.spawn(function()
                    local lastLeft = -1
                    while pollFrame and pollFrame.Parent and announcementSerial == serial and not pollVoted do
                        local left = math.max(0, math.ceil((untilMs - serverNowMs()) / 1000))
                        if left ~= lastLeft then
                            lastLeft = left
                            if left <= 0 then
                                if pollTimeTween then
                                    pollTimeTween:Cancel()
                                    pollTimeTween = nil
                                end
                                if pollTimeFill then pollTimeFill.Size = UDim2.new(0, 0, 1, 0) end
                                pollClock.Text = "Closed"
                                for i = 1, #optionRows do
                                    optionRows[i].button.Active = false
                                    tween(optionRows[i].button, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                                        BackgroundTransparency = 0.6
                                    })
                                end
                                pollStatus.Text = "Voting has closed"
                                break
                            end
                            pollClock.Text = tostring(left) .. "s left"
                        end
                        task.wait(1)
                    end
                end)
            end
        end

        fadeTo(0, 0.25)
        task.delay(duration, function()
            if announcementSerial ~= serial or not card.Parent then return end
            local waited = 0
            while askBox and askBox.Parent and (askBox:IsFocused() or askBusy) and waited < 60 do
                task.wait(0.5)
                waited = waited + 0.5
                if announcementSerial ~= serial or not card.Parent then return end
            end
            exitBanner()
        end)
    end)
end)

local themeColor = (function(hex, fallback)
    hex = tostring(hex or ""):gsub("#", "")
    if #hex ~= 6 or not hex:match("^%x+$") then return fallback end
    return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end)
local THEME_BG = themeColor((_CFG.THEME_BG ~= nil and _CFG.THEME_BG ~= "") and _CFG.THEME_BG or "{{THEME_BG}}", Color3.fromRGB(11, 11, 13))
local PROMPT_FOR_KEY = ((_CFG.RUNNER_KEY_PROMPT ~= nil and _CFG.RUNNER_KEY_PROMPT ~= "") and _CFG.RUNNER_KEY_PROMPT or "{{RUNNER_KEY_PROMPT}}") == "1"
local THEME_TEXT = themeColor((_CFG.THEME_TEXT ~= nil and _CFG.THEME_TEXT ~= "") and _CFG.THEME_TEXT or "{{THEME_TEXT}}", Color3.fromRGB(236, 236, 240))
local THEME_ACCENT = themeColor((_CFG.THEME_ACCENT ~= nil and _CFG.THEME_ACCENT ~= "") and _CFG.THEME_ACCENT or "{{THEME_ACCENT}}", nil)  
 
local THEME_X = {}
do
    local rawX = cfgv("THEME_EXTRA", "{{THEME_EXTRA}}")
    if rawX then for k, v in tostring(rawX):gmatch("(%w+)=([^|]*)") do THEME_X[k] = v end end
end
local THEME_MUTED = THEME_TEXT:Lerp(THEME_BG, 0.4)
local THEME_LINE = Color3.fromRGB(45, 45, 45)
local THEME_SURFACE = THEME_BG:Lerp(THEME_TEXT, 0.08)

local fontBold = Enum.Font.RobotoMono
local fontRegular = Enum.Font.RobotoMono
pcall(function()
    if not Enum.Font.RobotoMono then
        fontBold = Enum.Font.Code
        fontRegular = Enum.Font.Code
    end
end)

 
local LPUI = (function(opts)
    opts = opts or {}
    local TS = LPX.svc("TweenService")
    local UIS = LPX.svc("UserInputService")
    local UI = {}

    local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
    local bg = opts.bg or rgb(11, 11, 13)
    local text = opts.text or rgb(236, 236, 240)
    local accent = opts.accent or rgb(59, 130, 246)
    UI.T = {
        bg = bg,
        inset = bg:Lerp(rgb(0, 0, 0), 0.35),
        surface = bg:Lerp(text, 0.035),
        raised = bg:Lerp(text, 0.07),
        line = bg:Lerp(text, 0.09),
        lineStrong = bg:Lerp(text, 0.18),
        text = text,
        muted = text:Lerp(bg, 0.45),
        faint = text:Lerp(bg, 0.6),
        accent = accent,
        onAccent = rgb(255, 255, 255),
        branded = opts.accent ~= nil,  
        success = opts.success or rgb(34, 197, 94),
        warning = opts.warning or rgb(245, 158, 11),
        danger = opts.danger or rgb(239, 68, 68),
        info = accent,
        discord = rgb(88, 101, 242),
        radius = math.clamp(opts.radius or 12, 0, 24),
        accent2 = opts.accent2,
        bg2 = opts.bg2,
        angle = opts.angle or 135,
        icon = opts.icon,
    }
    local T = UI.T
    do
        local function lum(c) return .299 * c.R + .587 * c.G + .114 * c.B end
        local l = T.accent2 and (lum(T.accent) + lum(T.accent2)) / 2 or lum(T.accent)
        T.onAccent = l > .6 and rgb(14, 14, 16) or rgb(255, 255, 255)
    end

    local function face(weight)
        local ok, f = pcall(function()
            return Font.new("rbxasset://fonts/families/BuilderSans.json", weight)
        end)
        if ok and f then return f end
        ok, f = pcall(function() return Font.new("rbxasset://fonts/families/GothamSSm.json", weight) end)
        return ok and f or nil
    end
    UI.F = {
        regular = face(Enum.FontWeight.Regular),
        medium = face(Enum.FontWeight.Medium),
        bold = face(Enum.FontWeight.Medium),
    }
    local monoFace
    pcall(function() monoFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium) end)
    UI.F.mono = monoFace
     
     
    task.spawn(function()
        pcall(function()
            local labels = {}
            for _, f in pairs(UI.F) do
                local l = Instance.new("TextLabel")
                l.FontFace = f; l.Text = "Aa0"
                table.insert(labels, l)
            end
            LPX.svc("ContentProvider"):PreloadAsync(labels)
        end)
        UI.fontsReady = true
    end)

    local function new(class, props, children)
        local inst = Instance.new(class)
        local parent
        for k, v in pairs(props or {}) do
            if k == "Parent" then parent = v else inst[k] = v end
        end
        for _, c in ipairs(children or {}) do c.Parent = inst end
        if parent then inst.Parent = parent end
        return inst
    end
    UI.new = new
    function UI.corner(p, r) return new("UICorner", { CornerRadius = UDim.new(0, r or T.radius), Parent = p }) end
    function UI.gradient(inst, c1, c2, rot)
        return new("UIGradient", { Name = "LPGradient", Color = ColorSequence.new(c1, c2), Rotation = rot or T.angle, Parent = inst })
    end
    local function cardFill() return T.bg2 and rgb(255, 255, 255) or T.bg end
    local function paintCard(inst) if T.bg2 then UI.gradient(inst, T.bg, T.bg2) end end
    function UI.stroke(p, color, transp, thick)
        return new("UIStroke", {
            Color = color or T.line, Transparency = transp or 0, Thickness = thick or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p,
        })
    end
    function UI.pad(p, t, r, b, l)
        r = r or t; b = b or t; l = l or r
        return new("UIPadding", {
            PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
            PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l), Parent = p,
        })
    end
    function UI.list(p, gap, horizontal, align)
        return new("UIListLayout", {
            FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
            Padding = UDim.new(0, gap or 8), SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
            HorizontalAlignment = align or Enum.HorizontalAlignment.Left, Parent = p,
        })
    end
    function UI.tween(inst, t, props, style, dir)
        local tw
        pcall(function()
            tw = TS:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
            tw:Play()
        end)
        return tw
    end
    local tween = UI.tween

    function UI.isMobile()
        local small = false
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.X < 640 then small = true end
        end)
        return small or (UIS.TouchEnabled and not UIS.KeyboardEnabled)
    end

    function UI.copy(str)
        local ok = false
        pcall(function()
            local clip = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
            if clip then
                ok = pcall(clip, tostring(str))
            end
        end)
        return ok
    end
    function UI.open(url)
        pcall(function()
            local o = openurl or (syn and syn.open_url)
            if o then o(url) end
        end)
    end

    function UI.Text(o)
        local size = o.size or 14
        local lbl = new("TextLabel", {
            Name = o.name or "Text",
            BackgroundTransparency = 1,
            Size = o.width and UDim2.new(0, o.width, 0, 0) or UDim2.new(1, 0, 0, 0),
            AutomaticSize = o.width == "auto" and Enum.AutomaticSize.XY or Enum.AutomaticSize.Y,
            Text = o.text or "", TextSize = size, TextWrapped = o.wrap ~= false,
            TextColor3 = o.color or (o.muted and T.muted) or T.text,
            TextXAlignment = o.align or Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            RichText = o.rich or false,
            LayoutOrder = o.order or 0,
            Parent = o.parent,
        })
        if o.width == "auto" then lbl.Size = UDim2.new(0, 0, 0, 0) end
        local f = (o.mono and UI.F.mono) or (o.weight == "bold" and UI.F.bold) or (o.weight == "medium" and UI.F.medium) or UI.F.regular
        if f then pcall(function() lbl.FontFace = f end) else lbl.Font = Enum.Font.Gotham end
        lbl.LineHeight = o.lineHeight or 1.15
        return lbl
    end

    local LUCIDE = {
        alert = 10709753149, alertCircle = 10709752996, arrowRight = 10709768347, bell = 10709775704,
        check = 10709790644, success = 10709790387, chevronDown = 10709790948, chevronLeft = 10709791281,
        chevronRight = 10709791437, clock = 10709805144, copy = 10709812159, external = 10723346684,
        gamepad = 10723395215, info = 10723415903, key = 10723416652, link = 10723426722,
        loader = 10723433935, lock = 10723434711, logout = 10723434906, megaphone = 10734887454,
        chat = 10734888000, minus = 10734896206, plus = 10734924532, send = 10734943902,
        shield = 10734951847, shieldCheck = 10734951367, star = 10734966248, terminal = 10734982144,
        user = 10747373176, x = 10747384394, error = 10747383819,
    }
    UI.LUCIDE = LUCIDE
    if T.icon and not LUCIDE[T.icon] then T.icon = nil end
    local function iconImage(name)
        local id = LUCIDE[name] or LUCIDE.info
        return "rbxassetid://" .. tostring(id)
    end
    local function drawDiscord(p, c)
        local function f(w, h, x, y, rot, col, r)
            local fr = new("Frame", { AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, Size = UDim2.new(w, 0, h, 0),
                Position = UDim2.new(x, 0, y, 0), Rotation = rot or 0, BackgroundColor3 = col, Parent = p })
            UI.corner(fr, r or 99)
            return fr
        end
        f(.9, .6, .5, .56, 0, c); f(.26, .26, .24, .34, 45, c, 2); f(.26, .26, .76, .34, 45, c, 2)
        local eye = (LPX.st[p] and LPX.st[p].bg) or T.discord
        f(.15, .2, .36, .56, 0, eye).ZIndex = p.ZIndex + 1; f(.15, .2, .64, .56, 0, eye).ZIndex = p.ZIndex + 1
    end
     
     
     
    local DISCORD_PNG = "89504e470d0a1a0a0000000d4948445200000040000000400806000000aa6971de000004524944415478daed9a5d88156518c7ffcf26e12a24e6ae6ba59b81b5d1a796b0d242f481155110044917b642189bd5451f24155d5854c6625119418625067ddc05ddd4454962509829d24d164a5da4a4d6eedaae5d747e5dcc9c759c9d33f3ce3b739c36e607873d3bf3ccfff938cf7bcecc3323d5d4d4d4d4d4d4d4d4940b7003f040093a43c0f555e793156427b012781ef80a38c929060ae8de1ad1990076001b809b80995527dd1106f8612ce1389f17f0f1458aee38f07e580cf3f591fb40e02249f74b1a94b4d0f1b07b249d25a94bd2b9e1df79e1ab21e998a4e3927e97f447f87f43d2478efa8724bd2be93d33fbc5b7182ec97fc07f9f6ded4a7e55d599e5e06ed7bc9c9600305bd24f9216b4adbdcae5b0a48bcdec44966187a3e0c66994bcc2585f7031ccec0060a9a4efabcec8933e33fb31cdc0a5039eab3a8b02bc946590da01d3fcd36fb2dcccbe6bb533ab0336541d7d09bc9cb6b3650700cb24eda93afa92586a66fb9276a475c0c355475d220fb5da91d80140a7a4a39266551d79498c4b5a606663f11dad3a60f5ff287985b90c26ed685580b55547dc0656256d9cb20480c5920e561d6d1b4052b7991d8b6e4cea803bab8eb44d98a43be21b930a705b41479b25dd18be06251d28a07550c1726cea6d2a185bfa870bcc2a7009fa0370610bdd4d1e7a9b5b682d04f67bc638925580959ec22780de0ced4f73e87d96a1b5886046e8c3a551adf812b8d6b3b5861d46518f2af822caa221695d9a8199fd2ae915cf58af4b2bc0351e82487a23cbc8cc0e48fada416f8799fdec60b7c5b3002bd20ab0cc43f0a8991d77b4dded60b3d745c8cc0e2918a0e6e5b41c270b4030f65ae221d8c8613be660f34f0ebdcc915702a77d51473ba037a750939e1cb62e63f4f373e82df288b71b983ccd8f16c075c63f05c0f5e4e976079b5b4af699c4641794520049cf3804fc88a4f90e5addc08365f84c61b2dba30538af80603ff0444af297c9613e17612370498ade5392fa0bc43b27a900456f360e036f450307e6026b25ed94343b87d639927601f70173227a5700ef487ab160ac9dcd3733221bcf2e282a494392868023928e48baaa805697a46d61e2fb255da0e0be6219b4ad004d7a94efd7218b2b4bd49222c39ee81298e121345de998f246d244d5519d414e2615c0e7b472ba325e17a0c402dc25a94fc12468c453230f23925e5370dd72afa746f23504f0b4c780e14b827b880266026b804f8051cf814512a3a1e61ac287a380e5c04e0fadf5a9a5012e07767b087f4cec713660007816d80eec027e73d0391cda6e0f8f1d8869de1c16232fdf109b066515e24960ccc3d1eb0edaf3813e6045f8ea0332af13802d1ef18c028f7b2d14601ef02af0b7a3b30670b59733b778fa73243e010c0373cb70bc18d8eae0746bbb928fc4e2f2a4dadb409eb982b3f35ee04d9227b27f9652edec187a485e9a7f85dd5ae4aa365710eb813d910056b7ddf129ff4311bfdf028f015d67ca7f3c9825b80d30caf6bb8ee0a9d59a9a9a9a9a9a9a9a1a1ffe05945856135c4752010000000049454e44ae426082"
    local discordAsset
    local function getDiscordAsset()
        if discordAsset ~= nil then return discordAsset or nil end
        discordAsset = false
        pcall(function()
            local load = getcustomasset or getsynasset
            if not (writefile and load) then return end
            local path = "luaprotect-discord-v1.png"
            if not (isfile and isfile(path)) then
                writefile(path, (DISCORD_PNG:gsub("..", function(h) return string.char(tonumber(h, 16)) end)))
            end
            local id = load(path)
            if type(id) == "string" and id ~= "" then discordAsset = id end
        end)
        return discordAsset or nil
    end
    function UI.Icon(name, size, color, bgColor, parent)
        size = size or 16
        if name == "discord" and getDiscordAsset() then
            return new("ImageLabel", {
                Name = "Icon_discord", BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
                Image = getDiscordAsset(), ImageColor3 = color or T.text, ScaleType = Enum.ScaleType.Fit, Parent = parent,
            })
        end
        if name == "discord" then
            local holder = new("Frame", { Name = "Icon_discord", BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size), Parent = parent })
            if bgColor then LPX.st[holder] = { bg = bgColor } end
            drawDiscord(holder, color or T.text)
            return holder
        end
        return new("ImageLabel", {
            Name = "Icon_" .. tostring(name), BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
            Image = iconImage(name), ImageColor3 = color or T.text, ScaleType = Enum.ScaleType.Fit, Parent = parent,
        })
    end
    local function recolorIcon(holder, color)
        if holder:IsA("ImageLabel") then holder.ImageColor3 = color return end
        local maskColor = LPX.st[holder] and LPX.st[holder].bg
        for _, d in ipairs(holder:GetDescendants()) do
            if d:IsA("Frame") and not (maskColor and d.BackgroundColor3 == maskColor) then d.BackgroundColor3 = color end
        end
    end
    UI.recolorIcon = recolorIcon
    local function swapIcon(holder, name, color)
        if holder:IsA("ImageLabel") then
            holder.Image = iconImage(name); if color then holder.ImageColor3 = color end
        end
    end
    UI.swapIcon = swapIcon

    function UI.Screen(name, order, parentGui)
        name = LPN(name)
        pcall(function()
            for _, p in ipairs({ parentGui, LPX.svc("CoreGui") }) do
                if p then local old = p:FindFirstChild(name); while old do old:Destroy(); old = p:FindFirstChild(name) end end
            end
        end)
        local gui = new("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order or 30 })
        pcall(function() gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
        pcall(function()
            if Enum.ScreenInsets and Enum.ScreenInsets.DeviceSafeInsets then
                gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
                gui.IgnoreGuiInset = false
            else gui.IgnoreGuiInset = true end
        end)
        pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) elseif protect_gui then protect_gui(gui) end end)
        local ok = pcall(function() gui.Parent = parentGui end)
        if not ok or not gui.Parent then
            pcall(function() gui.Parent = LPX.svc("Players").LocalPlayer:WaitForChild("PlayerGui", 5) end)
        end
        return gui
    end

    local function pressable(btn, base, hover, press, scaleTarget)
        local scale = new("UIScale", { Parent = scaleTarget or btn })
        local disabled = false
        btn.MouseEnter:Connect(function() if not disabled then tween(btn, .14, { BackgroundColor3 = hover }) end end)
        btn.MouseLeave:Connect(function() if not disabled then tween(btn, .18, { BackgroundColor3 = base }); tween(scale, .18, { Scale = 1 }) end end)
        btn.MouseButton1Down:Connect(function() if not disabled then tween(btn, .08, { BackgroundColor3 = press }); tween(scale, .1, { Scale = .97 }) end end)
        btn.MouseButton1Up:Connect(function() if not disabled then tween(btn, .14, { BackgroundColor3 = hover }); tween(scale, .2, { Scale = 1 }) end end)
        return function(v) disabled = v end, function(nb, nh, np) base, hover, press = nb, nh, np end
    end

    local function isAccentVariant(v) return v == "accent" or (v == "primary" and T.branded) end
    local VARIANTS
    VARIANTS = {
        primary = function()
            if T.branded then return VARIANTS.accent() end
            return T.text, T.text:Lerp(T.bg, .1), T.text:Lerp(T.bg, .2), T.bg, nil
        end,
        accent = function()
            if T.accent2 then return rgb(255, 255, 255), rgb(238, 238, 238), rgb(212, 212, 212), T.onAccent, nil end
            return T.accent, T.accent:Lerp(rgb(255, 255, 255), .1), T.accent:Lerp(rgb(0, 0, 0), .15), T.onAccent, nil
        end,
        secondary = function() return T.raised, T.raised:Lerp(T.text, .06), T.raised:Lerp(T.text, .02), T.text, T.line end,
        ghost = function() return T.surface, T.raised, T.surface, T.text, nil end,
        danger = function() return T.danger, T.danger:Lerp(rgb(255, 255, 255), .1), T.danger:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
        success = function() return T.success, T.success:Lerp(rgb(255, 255, 255), .1), T.success:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
        discord = function() return T.discord, T.discord:Lerp(rgb(255, 255, 255), .1), T.discord:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
    }

     
    function UI.Button(o)
        local h = (o.size == "sm" and 32) or (o.size == "lg" and 48) or 40
        local base, hover, press, fg, border = VARIANTS[o.variant or "primary"]()
        local btn = new("TextButton", {
            Name = o.name or "Button", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = base,
            Size = o.full and UDim2.new(1, 0, 0, h) or UDim2.new(0, o.width or 0, 0, h),
            AutomaticSize = (o.full or o.width) and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(btn, o.radius or T.radius)
        local grad
        local function syncGradient(variant)
            if isAccentVariant(variant) and T.accent2 then
                if not grad then grad = UI.gradient(btn, T.accent, T.accent2) end
            elseif grad then grad:Destroy(); grad = nil end
        end
        syncGradient(o.variant or "primary")
        local stroke = border and UI.stroke(btn, border) or nil
        UI.pad(btn, 0, (o.size == "sm") and 12 or 16)
        local inner = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = btn })
        UI.list(inner, 8, true, Enum.HorizontalAlignment.Center)
        local iconSize = (o.size == "sm") and 14 or 16
        local icon
        if o.icon then icon = UI.Icon(o.icon, iconSize, fg, base, inner); icon.LayoutOrder = 1 end
        local label = UI.Text({ text = o.text or "", size = (o.size == "sm") and 13 or 14, weight = "medium",
            color = fg, width = "auto", wrap = false, order = 2, parent = inner })
        label.TextYAlignment = Enum.TextYAlignment.Center
        local iconR
        if o.iconRight then iconR = UI.Icon(o.iconRight, iconSize, fg, base, inner); iconR.LayoutOrder = 3 end
        if not (o.full or o.width) then
            inner.AutomaticSize = Enum.AutomaticSize.X; inner.Size = UDim2.new(0, 0, 1, 0)
        end
        local setDisabled, setColors = pressable(btn, base, hover, press)
        local api = { instance = btn, label = label, icon = icon }
        local busy = false
        local spinner
        function api.setText(t) label.Text = t end
        function api.setIcon(name)
            if icon then swapIcon(icon, name, fg) else icon = UI.Icon(name, iconSize, fg, base, inner); icon.LayoutOrder = 1 end
        end
        function api.setVariant(v)
            base, hover, press, fg, border = VARIANTS[v]()
            syncGradient(v)
            setColors(base, hover, press)
            tween(btn, .18, { BackgroundColor3 = base }); label.TextColor3 = fg
            if icon then recolorIcon(icon, fg) end
            if stroke then stroke.Transparency = border and 0 or 1 end
        end
        function api.setDisabled(v)
            setDisabled(v); btn.Active = not v
            tween(btn, .15, { BackgroundTransparency = v and .5 or 0 })
            label.TextTransparency = v and .4 or 0
        end
        function api.setLoading(v)
            busy = v
            api.setDisabled(v)
            if v and not spinner then
                spinner = UI.Spinner({ size = iconSize, color = fg, parent = inner }); spinner.instance.LayoutOrder = 0
                if icon then icon.Visible = false end
            elseif not v and spinner then
                spinner.destroy(); spinner = nil
                if icon then icon.Visible = true end
            end
        end
        function api.flash(t, ic, v, secs)
            local oldText, oldIcon = label.Text, nil
            label.Text = t
            if ic then
                if icon then swapIcon(icon, ic, fg) else api.setIcon(ic) end
            end
            if v then api.setVariant(v) end
            task.delay(secs or 1.6, function()
                if not btn.Parent then return end
                label.Text = oldText
                if v then api.setVariant(o.variant or "primary") end
                if ic and icon then if o.icon then swapIcon(icon, o.icon, fg) else icon:Destroy(); icon = nil end end
            end)
        end
        btn.MouseButton1Click:Connect(function()
            if busy or not btn.Active then return end
            if o.onClick then task.spawn(o.onClick, api) end
        end)
        return api
    end

     
    function UI.IconButton(o)
        local s = o.size or 36
        local base, hover, press, fg = VARIANTS[o.variant or "ghost"]()
        if o.variant == nil then base = T.surface; hover = T.raised; press = T.line; fg = T.muted end
        local iconGradient = isAccentVariant(o.variant) and T.accent2 and not o.transparent
        local btn = new("TextButton", {
            Name = o.name or "IconButton", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = base, BackgroundTransparency = o.transparent and 1 or 0,
            Size = UDim2.new(0, s, 0, s), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(btn, o.radius or T.radius)
        if iconGradient then UI.gradient(btn, T.accent, T.accent2) end
        local icon = UI.Icon(o.icon, o.iconSize or math.floor(s * .44), o.color or fg, base, btn)
        icon.AnchorPoint = Vector2.new(.5, .5); icon.Position = UDim2.new(.5, 0, .5, 0)
        if o.transparent then
            btn.MouseEnter:Connect(function() tween(btn, .14, { BackgroundTransparency = 0, BackgroundColor3 = hover }); recolorIcon(icon, T.text) end)
            btn.MouseLeave:Connect(function() tween(btn, .18, { BackgroundTransparency = 1 }); recolorIcon(icon, o.color or fg) end)
            new("UIScale", { Parent = btn })
        else
            pressable(btn, base, hover, press)
        end
        btn.MouseButton1Click:Connect(function() if o.onClick then task.spawn(o.onClick) end end)
        return { instance = btn, icon = icon, setIcon = function(n, c) swapIcon(icon, n, c or o.color or fg) end }
    end

     
    function UI.Spinner(o)
        local s = o.size or 16
        local holder = new("Frame", { Name = "Spinner", BackgroundTransparency = 1, Size = UDim2.new(0, s, 0, s), Parent = o.parent })
        local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = holder })
        UI.corner(r, 999)
        local st = new("UIStroke", { Color = o.color or T.accent, Thickness = math.max(2, math.floor(s / 8)), Parent = r })
        new("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.75, 1), NumberSequenceKeypoint.new(1, 1) }),
            Parent = st,
        })
        local alive = true
        task.spawn(function()
            local rs = LPX.svc("RunService")
            while alive and holder.Parent do r.Rotation = (r.Rotation + 6) % 360; rs.RenderStepped:Wait() end
        end)
        return { instance = holder, destroy = function() alive = false; holder:Destroy() end }
    end

     
    function UI.Input(o)
        local h = o.height or 44
        local frame = new("Frame", {
            Name = o.name or "Input", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, h), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(frame)
        local stroke = UI.stroke(frame, T.line)
        local left = 14
        local icon
        if o.icon then
            icon = UI.Icon(o.icon, 16, T.faint, T.surface, frame)
            icon.AnchorPoint = Vector2.new(0, .5); icon.Position = UDim2.new(0, 14, .5, 0)
            left = 40
        end
        local rightPad = o.trailingWidth or 14
        local box = new("TextBox", {
            Name = "Field", BackgroundTransparency = 1, ClearTextOnFocus = false,
            Position = UDim2.new(0, left, 0, 0), Size = UDim2.new(1, -(left + rightPad), 1, 0),
            Text = o.text or "", PlaceholderText = o.placeholder or "", PlaceholderColor3 = T.faint,
            TextColor3 = T.text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
            ClipsDescendants = true, Parent = frame,
        })
        local f = (o.mono and UI.F.mono) or UI.F.regular
        if f then pcall(function() box.FontFace = f end) end
        local trailing = new("Frame", {
            Name = "Trailing", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5),
            Position = UDim2.new(1, -4, .5, 0), Size = UDim2.new(0, 0, 1, -8),
            AutomaticSize = Enum.AutomaticSize.X, Parent = frame,
        })
        UI.list(trailing, 4, true, Enum.HorizontalAlignment.Right)
        box.Focused:Connect(function()
            tween(stroke, .15, { Color = T.accent }); tween(frame, .15, { BackgroundColor3 = T.raised })
            if icon then recolorIcon(icon, T.muted) end
        end)
        box.FocusLost:Connect(function(enter)
            tween(stroke, .2, { Color = T.line }); tween(frame, .2, { BackgroundColor3 = T.surface })
            if icon then recolorIcon(icon, T.faint) end
            if enter and o.onSubmit then o.onSubmit(box.Text) end
        end)
        if o.onChange then box:GetPropertyChangedSignal("Text"):Connect(function() o.onChange(box.Text) end) end
        if o.keyHint then UI.Keycap({ text = o.keyHint, parent = trailing, order = 99 }) end
        local api = { instance = frame, box = box, trailing = trailing }
        function api.get() return (box.Text:gsub("^%s*(.-)%s*$", "%1")) end
        function api.set(t) box.Text = t end
        function api.setError(on)
            tween(stroke, .15, { Color = on and T.danger or T.line })
            if on then
                local p = frame.Position
                task.spawn(function()
                    for _, dx in ipairs({ 6, -5, 4, -2, 0 }) do
                        frame.Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset); task.wait(.035)
                    end
                end)
            end
        end
        function api.fitTrailing()
            task.defer(function() box.Size = UDim2.new(1, -(left + trailing.AbsoluteSize.X + 10), 1, 0) end)
        end
        return api
    end

     
    function UI.CopyButton(o)
        local btn
        btn = UI.Button({ text = o.text or "Copy", icon = "copy", variant = "ghost", size = "sm", order = o.order, parent = o.parent,
            onClick = function()
                local ok = UI.copy(o.getText and o.getText() or o.value or "")
                btn.flash(ok and "Copied" or "Failed", ok and "check" or "x", nil, 1.4)
                if o.onCopy then o.onCopy(ok) end
            end })
        btn.instance.BackgroundTransparency = 1
        btn.label.TextColor3 = T.muted
        if btn.icon then recolorIcon(btn.icon, T.muted) end
        btn.instance.MouseEnter:Connect(function() btn.label.TextColor3 = T.text; if btn.icon then recolorIcon(btn.icon, T.text) end end)
        btn.instance.MouseLeave:Connect(function() btn.label.TextColor3 = T.muted; if btn.icon then recolorIcon(btn.icon, T.muted) end end)
        return btn
    end

     
    function UI.CodeBox(o)
        local frame = new("Frame", {
            Name = o.name or "CodeBox", BackgroundColor3 = T.inset, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(frame, 12)
        UI.stroke(frame, T.line)
        UI.pad(frame, 16, 12, 16, 16)
        local copyText = o.copyText
        local top = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = frame })
        UI.list(top, 8)
        if o.label then UI.Text({ text = o.label, size = 12, color = T.faint, order = 1, parent = top }) end
        local code = UI.Text({ text = o.code or "", size = o.codeSize or 14, mono = true, color = T.text:Lerp(T.bg, .15), order = 2, parent = top })
        code.Size = UDim2.new(1, -92, 0, 0)
        code.LineHeight = 1.35
        local cb = UI.CopyButton({ parent = frame, getText = function() return copyText or code.Text end })
        cb.instance.AnchorPoint = Vector2.new(1, 0); cb.instance.Position = UDim2.new(1, 4, 0, -6)
        local api = { instance = frame, code = code }
        function api.set(t, copy) code.Text = t; copyText = copy end
        return api
    end

     
    function UI.KeyValue(o)
        local f = new("Frame", { Name = "KeyValue", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(f, 12)
        local labelW = o.labelWidth or 0.36
        local vals = {}
        for i, r in ipairs(o.rows or {}) do
            local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = f })
            local k = UI.Text({ text = r[1], size = 14, color = T.faint, parent = row }); k.Size = UDim2.new(labelW, -8, 0, 0)
            local v = UI.Text({ text = r[2], size = 14, color = T.text:Lerp(T.bg, .12), parent = row })
            v.Size = UDim2.new(1 - labelW, 0, 0, 0); v.Position = UDim2.new(labelW, 0, 0, 0)
            vals[r[1]] = v
        end
        return { instance = f, values = vals }
    end

     
    function UI.ListItem(o)
        local wrap = new("Frame", { Name = "ListItem", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(wrap, 0)
        local head = new("TextButton", { Name = "Head", AutoButtonColor = false, Text = "", BackgroundColor3 = T.raised,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 72), LayoutOrder = 1, Parent = wrap })
        UI.pad(head, 0, 20, 0, 20)
        local c = UI.toneColor(o.tone or "danger")
        local chip = new("Frame", { AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, .5, 0), Size = UDim2.new(0, 40, 0, 32),
            BackgroundColor3 = c, BackgroundTransparency = .86, BorderSizePixel = 0, Parent = head })
        UI.corner(chip, 8)
        local n = UI.Text({ text = tostring(o.count or 1), size = 14, weight = "medium", color = c, align = Enum.TextXAlignment.Center, parent = chip })
        n.Size = UDim2.new(1, 0, 1, 0); n.AutomaticSize = Enum.AutomaticSize.None; n.TextYAlignment = Enum.TextYAlignment.Center
        local col = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 56, .5, 0),
            Size = UDim2.new(1, -180, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = head })
        UI.list(col, 4)
        local t = UI.Text({ text = o.title or "", size = 14, mono = true, wrap = false, order = 1, parent = col })
        t.TextTruncate = Enum.TextTruncate.AtEnd; t.AutomaticSize = Enum.AutomaticSize.None; t.Size = UDim2.new(1, 0, 0, 18)
        if o.meta then UI.Text({ text = o.meta, size = 13, color = T.faint, order = 2, parent = col }) end
        local right = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0),
            Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, Parent = head })
        UI.list(right, 8, true, Enum.HorizontalAlignment.Right)
        UI.CopyButton({ order = 1, parent = right, value = o.copyText or o.title })
        local chev = UI.Icon("chevronRight", 16, T.faint, nil, right); chev.LayoutOrder = 2
        local body = new("Frame", { Name = "Body", BackgroundColor3 = T.bg, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 2, Parent = wrap })
        UI.pad(body, 20, 20, 20, 20)
        UI.list(body, 16)
        if o.build then pcall(o.build, body) end
        local divider = UI.Divider({ parent = wrap, order = 3 })
        local topDivider = UI.Divider({ parent = wrap, order = 1 }); topDivider.Visible = false
        local open = false
        local function set(v)
            open = v; body.Visible = v; topDivider.Visible = v
            topDivider.LayoutOrder = 1; body.LayoutOrder = 2; head.LayoutOrder = 0
            swapIcon(chev, v and "chevronDown" or "chevronRight")
        end
        head.MouseEnter:Connect(function() tween(head, .15, { BackgroundTransparency = .5 }) end)
        head.MouseLeave:Connect(function() tween(head, .2, { BackgroundTransparency = 1 }) end)
        head.MouseButton1Click:Connect(function() set(not open) end)
        if o.expanded then set(true) end
        return { instance = wrap, body = body, divider = divider, setOpen = set }
    end

     
    function UI.List(o)
        local f = new("Frame", { Name = "List", BackgroundColor3 = T.surface, BorderSizePixel = 0, ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(f, 20)
        UI.stroke(f, T.line)
        UI.list(f, 0)
        return f
    end

     
    local function toneColor(tone)
        return (tone == "accent" and T.accent) or (tone == "success" and T.success) or (tone == "warning" and T.warning)
            or (tone == "danger" and T.danger) or (tone == "discord" and T.discord) or T.muted
    end
    UI.toneColor = toneColor
    function UI.Dot(color, parent, size)
        local d = new("Frame", { Name = "Dot", BackgroundColor3 = color, BorderSizePixel = 0,
            Size = UDim2.new(0, size or 6, 0, size or 6), Parent = parent })
        UI.corner(d, 99)
        return d
    end
     
    function UI.Keycap(o)
        local k = new("Frame", { Name = "Keycap", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 0, o.height or 24), AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(k, 6)
        UI.stroke(k, T.lineStrong)
        new("Frame", { BackgroundColor3 = T.inset, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 2, 1, 0), Size = UDim2.new(1, -4, 0, 2), ZIndex = 0, Parent = k })
        UI.pad(k, 0, 8)
        local t = UI.Text({ text = o.text or "", size = o.size or 12, mono = true, color = T.muted, width = "auto", wrap = false, parent = k })
        t.TextYAlignment = Enum.TextYAlignment.Center
        t.AutomaticSize = Enum.AutomaticSize.X; t.Size = UDim2.new(0, 0, 1, 0)
        return k
    end
    function UI.Badge(o)
        local b = new("Frame", {
            Name = "Badge", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(b, 6)
        UI.stroke(b, T.line)
        UI.pad(b, 0, 8)
        UI.list(b, 8, true)
        if o.tone and o.tone ~= "neutral" then UI.Dot(toneColor(o.tone), b).LayoutOrder = 1 end
        local t = UI.Text({ text = o.text, size = 12, color = T.muted, width = "auto", wrap = false, order = 2, parent = b })
        t.TextYAlignment = Enum.TextYAlignment.Center
        return b
    end

     
    function UI.Alert(o)
        local c = toneColor(o.tone or "accent")
        local f = new("Frame", {
            Name = "Alert", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(f, 12)
        UI.stroke(f, T.line)
        UI.pad(f, 12, 16, 12, 16)
        local dot = UI.Dot(c, f)
        dot.Position = UDim2.new(0, 0, 0, o.title and 7 or 6)
        local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0, 0),
            Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = f })
        UI.list(col, 4)
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = 1, parent = col }) end
        local body = UI.Text({ text = o.text or "", size = 13, muted = true, order = 2, parent = col })
        local api = { instance = f, dot = dot }
        function api.set(t) body.Text = t end
        return api
    end

     
    function UI.Progress(o)
        local track = new("Frame", {
            Name = "Progress", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, o.height or 6), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(track, 99)
        local fillGradient = (o.tone or "accent") == "accent" and T.accent2
        local fill = new("Frame", { BackgroundColor3 = fillGradient and rgb(255, 255, 255) or toneColor(o.tone or "accent"), BorderSizePixel = 0,
            Size = UDim2.new(math.clamp(o.value or 0, 0, 1), 0, 1, 0), Parent = track })
        UI.corner(fill, 99)
        if fillGradient then UI.gradient(fill, T.accent, T.accent2, 0) end
        return { instance = track, fill = fill, set = function(v, t) tween(fill, t or .3, { Size = UDim2.new(math.clamp(v, 0, 1), 0, 1, 0) }, Enum.EasingStyle.Linear) end }
    end

    function UI.Divider(o)
        return new("Frame", { Name = "Divider", BackgroundColor3 = T.line, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1), LayoutOrder = (o and o.order) or 0, Parent = o and o.parent })
    end

     
    function UI.Toggle(o)
        local row = new("TextButton", { Name = "Toggle", AutoButtonColor = false, Text = "", BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 28), LayoutOrder = o.order or 0, Parent = o.parent })
        local lbl = UI.Text({ text = o.label or "", size = 14, parent = row })
        lbl.Size = UDim2.new(1, -52, 1, 0); lbl.TextYAlignment = Enum.TextYAlignment.Center
        local track = new("Frame", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0),
            Size = UDim2.new(0, 40, 0, 22), BorderSizePixel = 0, Parent = row })
        UI.corner(track, 99)
        local knob = new("Frame", { AnchorPoint = Vector2.new(0, .5), Size = UDim2.new(0, 16, 0, 16),
            BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Parent = track })
        UI.corner(knob, 99)
        local value = o.value and true or false
        local function render(anim)
            local t = anim and .2 or 0
            tween(track, t, { BackgroundColor3 = value and T.accent or T.lineStrong })
            tween(knob, t, { Position = UDim2.new(0, value and 21 or 3, .5, 0) })
        end
        render(false)
        row.MouseButton1Click:Connect(function() value = not value; render(true); if o.onChange then o.onChange(value) end end)
        return { instance = row, get = function() return value end, set = function(v) value = v; render(true) end }
    end

     
    function UI.Rating(o)
        local row = new("Frame", { Name = "Rating", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, o.size or 36),
            LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(row, 4, true, o.align or Enum.HorizontalAlignment.Center)
        local value, stars = o.value or 0, {}
        local function render(v)
            for i, s in ipairs(stars) do
                local on = i <= v
                recolorIcon(s.icon, on and T.text or T.lineStrong)
                tween(s.scale, .18, { Scale = on and 1 or .9 })
            end
        end
        for i = 1, (o.count or 5) do
            local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
                Size = UDim2.new(0, o.size or 36, 0, o.size or 36), LayoutOrder = i, Parent = row })
            local ic = UI.Icon("star", math.floor((o.size or 36) * .7), T.lineStrong, nil, b)
            ic.AnchorPoint = Vector2.new(.5, .5); ic.Position = UDim2.new(.5, 0, .5, 0)
            local sc = new("UIScale", { Scale = .9, Parent = ic })
            stars[i] = { icon = ic, scale = sc }
            b.MouseEnter:Connect(function() render(i) end)
            b.MouseLeave:Connect(function() render(value) end)
            b.MouseButton1Click:Connect(function() value = i; render(i); if o.onChange then o.onChange(i) end end)
        end
        render(value)
        return { instance = row, get = function() return value end }
    end

     
    function UI.Card(o)
        local f = new("Frame", { Name = o.name or "Card", BackgroundColor3 = o.color or T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(f)
        UI.stroke(f, T.line)
        UI.pad(f, o.padding or 16)
        UI.list(f, o.gap or 10)
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = -2, parent = f }) end
        if o.text then UI.Text({ text = o.text, size = 13, muted = true, order = -1, parent = f }) end
        return f
    end

    function UI.Row(o)
        local f = new("Frame", { Name = o.name or "Row", BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, o.height or 0), AutomaticSize = o.height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent })
        local l = UI.list(f, o.gap or 8, true, o.align)
        if o.wrap then l.Wraps = true end
        return f
    end

     
    local function fadeTree(root, show, t)
        for _, obj in ipairs(root:GetDescendants()) do
            pcall(function()
                local st = LPX.st[obj]
                if not st then st = {}; LPX.st[obj] = st end
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    if st.t == nil then st.t = obj.TextTransparency end
                    tween(obj, t, { TextTransparency = show and st.t or 1 })
                end
                if obj:IsA("GuiObject") then
                    if st.b == nil then st.b = obj.BackgroundTransparency end
                     
                     
                    if show then
                        if st.b < 1 then tween(obj, t, { BackgroundTransparency = st.b }) end
                    elseif obj.BackgroundTransparency < 1 then
                        tween(obj, t, { BackgroundTransparency = 1 })
                    end
                end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    if st.i == nil then st.i = obj.ImageTransparency end
                    tween(obj, t, { ImageTransparency = show and st.i or 1 })
                end
                if obj:IsA("UIStroke") then
                    if st.t == nil then st.t = obj.Transparency end
                    tween(obj, t, { Transparency = show and st.t or 1 })
                end
            end)
        end
    end
    UI.fadeTree = fadeTree

     
     
     
    function UI.Modal(o)
        local gui = UI.Screen(o.name or "LPUIModal", o.order or 35, o.parentGui)
        local mobile = UI.isMobile()
        local backdrop = new("TextButton", { Name = "Backdrop", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, -400, 0, -400), Size = UDim2.new(1, 800, 1, 800), Parent = gui })
        local width = o.width or 420
         
         
        local card = new("TextButton", {
            Name = "Card", BackgroundColor3 = cardFill(), BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, Selectable = false,
            AnchorPoint = mobile and Vector2.new(.5, 1) or Vector2.new(.5, .5),
            Position = mobile and UDim2.new(.5, 0, 1, 40) or UDim2.new(.5, 0, .5, 12),
            Size = mobile and UDim2.new(1, -16, 0, 0) or UDim2.new(1, -32, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Active = true, Parent = gui,
        })
        new("UISizeConstraint", { MaxSize = Vector2.new(mobile and 640 or width, math.huge), Parent = card })
        UI.corner(card, T.radius + 8)
        paintCard(card)
        UI.stroke(card, T.line)
                UI.pad(card, 24, 24, 24, 24)
        UI.list(card, 20)

        local bannerHolder
        if o.banner and tostring(o.banner):match("^%d+$") then
             
             
            local bannerH = mobile and 120 or 150
            local slot = new("Frame", { Name = "Banner", BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, bannerH - 24), LayoutOrder = -1, Parent = card })
            local holder = new("Frame", { Name = "BannerImage", BackgroundTransparency = 1, ClipsDescendants = true,
                Position = UDim2.new(0, -24, 0, -24), Size = UDim2.new(1, 48, 0, bannerH), Parent = slot })
            bannerHolder = holder
            local layers = {}
            local function layer(offset, transparency, sizeAdd)
                local img = new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
                    Image = "rbxassetid://" .. o.banner, ImageTransparency = transparency,
                    AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, offset.X, .5, offset.Y),
                    Size = UDim2.new(1, sizeAdd, 1, sizeAdd), Parent = holder })
                 
                 
                UI.corner(img, T.radius + 8)
                layers[#layers + 1] = img
                return img
            end
            local base = layer(Vector2.new(0, 0), 0, 0)
            new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.55, .15), NumberSequenceKeypoint.new(1, 1) }), Parent = base })
            for _, d in ipairs({ Vector2.new(-3, 2), Vector2.new(3, 2), Vector2.new(0, 4) }) do
                local copy = layer(d, .55, 10)
                new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.45, 1), NumberSequenceKeypoint.new(.75, .35), NumberSequenceKeypoint.new(1, 1) }), Parent = copy })
            end
             
            task.spawn(function()
                local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. o.banner) end)
                local d = ok and type(objs) == "table" and objs[1] or nil
                if d and typeof(d) == "Instance" and d:IsA("Decal") and d.Texture ~= "" then
                    for _, img in ipairs(layers) do pcall(function() img.Image = d.Texture end) end
                end
            end)
        end

        local header = new("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0, Parent = card })
        local textLeft = 0
        local headIcon = o.icon or T.icon
        if headIcon then
            local ic = UI.Icon(headIcon, 18, o.iconTone and toneColor(o.iconTone) or (o.icon and (T.branded and T.accent or T.muted) or T.accent), nil, header)
            ic.Position = UDim2.new(0, 0, 0, 3)
            textLeft = 30
        end
        local actions = new("Frame", { Name = "Actions", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 2), Size = UDim2.new(0, 0, 0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = header })
        UI.list(actions, 4, true, Enum.HorizontalAlignment.Right)
        if bannerHolder then
            actions.Parent = bannerHolder
            actions.Position = UDim2.new(1, -12, 0, 12)
            actions.ZIndex = 5
            actions.BackgroundColor3 = rgb(0, 0, 0)
            actions.BackgroundTransparency = .45
            UI.corner(actions, 18)
            UI.pad(actions, 0, 2, 0, 2)
        end
        local titles = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, textLeft, 0, 0),
            Size = UDim2.new(1, -textLeft - (bannerHolder and 0 or 90), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = header })
        UI.list(titles, 2)
        new("UISizeConstraint", { MinSize = Vector2.new(0, 24), Parent = titles })
        local titleLbl = UI.Text({ text = o.title or "", size = 17, weight = "medium", order = 1, parent = titles })
        local subLbl
        if o.subtitle then subLbl = UI.Text({ text = o.subtitle, size = 14, muted = true, order = 2, parent = titles }) end

        local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = card })
        UI.list(body, o.gap or 12)

        local api = { gui = gui, card = card, body = body, header = header, actions = actions, title = titleLbl, subtitle = subLbl, mobile = mobile }
        local closed = false
         
         
        function api.close(reason)
            if closed then return end
            closed = true
            pcall(function()
                for _, d in ipairs(card:GetDescendants()) do if d:IsA("TextBox") then d:ReleaseFocus() end end
            end)
            local exitTime = .2
            fadeTree(gui, false, exitTime)
            tween(card, exitTime, { Position = mobile and UDim2.new(.5, 0, 1, 24) or UDim2.new(.5, 0, .5, 8) })
            task.delay(exitTime + .04, function() pcall(function() gui:Destroy() end) end)
            if o.onClose then task.spawn(o.onClose, reason) end
        end
        function api.addAction(opts2)
            opts2.parent = actions; opts2.transparent = opts2.transparent ~= false; opts2.size = opts2.size or 34
            return UI.IconButton(opts2)
        end
        if o.dismissable ~= false then
            api.addAction({ icon = "x", name = "Close", order = 99, onClick = function() api.close("button") end })
        end
        function api.show()
            fadeTree(gui, false, 0)
            task.spawn(function()
                local t0 = os.clock()
                while not UI.fontsReady and os.clock() - t0 < 0.6 do task.wait() end
                tween(card, .32, { Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(.5, 0, .5, 0) })
                fadeTree(gui, true, .25)
                backdrop.BackgroundTransparency = 1
                tween(backdrop, .25, { BackgroundTransparency = .4 })
            end)
        end
        function api.watchKeyboard(box)
            if not UIS.TouchEnabled then return end
            box.Focused:Connect(function()
                local cam = workspace.CurrentCamera
                local vy = cam and cam.ViewportSize.Y or 0
                if vy > 0 then tween(card, .2, { Position = mobile and UDim2.new(.5, 0, 0, math.floor(vy * .55)) or UDim2.new(.5, 0, 0, math.floor(math.max(vy * .32, card.AbsoluteSize.Y / 2 + 12))) }) end
            end)
            box.FocusLost:Connect(function()
                if not closed then tween(card, .2, { Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(.5, 0, .5, 0) }) end
            end)
        end
        return api
    end

     
    local toastState = { gui = nil, stack = nil, entries = {}, serial = 0 }
    UI.toastLimit = 4
    local TOAST_ICON = { success = "success", danger = "error", warning = "alert", accent = "info", neutral = "bell", discord = "discord" }
    function UI.Toast(o)
        local parentGui = o.parentGui
        if not (toastState.gui and toastState.gui.Parent) then
            toastState.gui = UI.Screen(o.screenName or "LuaProtectConsoleNotifications", 25, parentGui)
            local mobile = UI.isMobile()
            toastState.stack = new("Frame", {
                Name = "NotificationStack", BackgroundTransparency = 1,
                AnchorPoint = mobile and Vector2.new(.5, 0) or Vector2.new(1, 1),
                Position = mobile and UDim2.new(.5, 0, 0, 8) or UDim2.new(1, -16, 1, -16),
                Size = mobile and UDim2.new(1, -16, 0, 0) or UDim2.new(0, 348, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, Parent = toastState.gui,
            })
            local l = UI.list(toastState.stack, 0)
            l.VerticalAlignment = mobile and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
            toastState.mobile = mobile
        end
        while #toastState.entries >= UI.toastLimit do toastState.entries[1].dismiss(true) end
        toastState.serial = toastState.serial + 1
        local mobile = toastState.mobile
        local tone = o.tone or "accent"
        local c = toneColor(tone)
        local dur = o.duration or 4.5

         
         
        local GAP = 8
        local slot = new("Frame", { Name = "ToastSlot", BackgroundTransparency = 1, ClipsDescendants = false,
            Size = UDim2.new(1, 0, 0, 0), LayoutOrder = mobile and -toastState.serial or toastState.serial,
            Parent = toastState.stack })
        local card = new("Frame", { Name = "Toast", BackgroundColor3 = cardFill(), BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Position = mobile and UDim2.new(0, 0, 0, -16) or UDim2.new(0, 40, 0, 0), Parent = slot })
        UI.corner(card, T.radius + 2)
        paintCard(card)
        local cardStroke = UI.stroke(card, T.line)
        UI.pad(card, 14, 14, 18, 14)

        local tile = new("Frame", { Name = "IconTile", BackgroundColor3 = c, BackgroundTransparency = .88, BorderSizePixel = 0,
            Size = UDim2.new(0, 32, 0, 32), Parent = card })
        UI.corner(tile, 9)
        local ic = UI.Icon(o.icon or ((tone == "accent" or tone == "neutral") and T.icon) or TOAST_ICON[tone] or "info", 16, c, nil, tile)
        ic.AnchorPoint = Vector2.new(.5, .5); ic.Position = UDim2.new(.5, 0, .5, 0)

        local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 0),
            Size = UDim2.new(1, -72, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = card })
        UI.list(col, 2)
        new("UISizeConstraint", { MinSize = Vector2.new(0, 32), Parent = col })
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = 1, parent = col }) end
        if o.text and o.text ~= "" then UI.Text({ text = o.text, size = 13, muted = true, order = 2, parent = col }) end
        local stackOpen = false
        local onStackToggle  
        if o.detail and o.detail ~= "" then
            local lines, shown = {}, 0
            for line in tostring(o.detail):gmatch("[^\n]+") do
                shown = shown + 1
                if shown <= 14 then lines[#lines + 1] = (line:gsub("^%s+", "")) end
            end
            if shown > 14 then lines[#lines + 1] = "... " .. (shown - 14) .. " more lines" end
            local stackBox = new("Frame", { Name = "StackTrace", BackgroundColor3 = T.inset, BorderSizePixel = 0,
                Size = UDim2.new(1, 28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false,
                LayoutOrder = 5, Parent = col })
            UI.corner(stackBox, 10)
            UI.stroke(stackBox, T.line)
            UI.pad(stackBox, 8, 8, 12, 12)
            local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Parent = stackBox })
            local cap = UI.Text({ text = "Stack trace", size = 12, color = T.faint, wrap = false, parent = head })
            cap.AutomaticSize = Enum.AutomaticSize.None; cap.Size = UDim2.new(1, -90, 1, 0); cap.TextYAlignment = Enum.TextYAlignment.Center
            local copy = UI.CopyButton({ parent = head, value = o.detail })
            copy.instance.AnchorPoint = Vector2.new(1, .5); copy.instance.Position = UDim2.new(1, 4, .5, 0)
            local scroller = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
                ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 3,
                ScrollBarImageColor3 = T.lineStrong, Parent = stackBox })
            local codeLabel = UI.Text({ text = table.concat(lines, "\n"), size = 11, mono = true, width = "auto", wrap = false,
                color = T.text:Lerp(T.bg, .2), parent = scroller })
            codeLabel.LineHeight = 1.4
            UI.pad(scroller, 0, 0, 6, 0)
            local toggle
            toggle = UI.Button({ text = "Show stack", icon = "chevronRight", variant = "ghost", size = "sm", order = 4, parent = col,
                onClick = function()
                    stackOpen = not stackOpen
                    stackBox.Visible = stackOpen
                    if onStackToggle then onStackToggle(stackOpen) end
                    toggle.setText(stackOpen and "Hide stack" or "Show stack")
                    toggle.setIcon(stackOpen and "chevronDown" or "chevronRight")
                end })
            toggle.instance.BackgroundTransparency = 1
            toggle.instance.Size = UDim2.new(0, 0, 0, 26)
            local tp = toggle.instance:FindFirstChildOfClass("UIPadding")
            if tp then tp.PaddingLeft = UDim.new(0, 0) end
            toggle.label.TextColor3 = T.muted
            if toggle.icon then recolorIcon(toggle.icon, T.muted) end
        end
        if o.action then
            local b = UI.Button({ text = o.action.text, size = "sm", variant = "secondary", order = 3, parent = col,
                onClick = function() o.action.onClick() end })
            b.instance.Size = UDim2.new(0, 0, 0, 28)
        end

        local track = new("Frame", { Name = "Progress", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 12), Size = UDim2.new(1, 0, 0, 2), Parent = card })
        UI.corner(track, 99)
        local fill = new("Frame", { Name = "Fill", BackgroundColor3 = c, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0), Parent = track })
        UI.corner(fill, 99)

        local entry = { card = card, slot = slot }
        local closeBtn = UI.IconButton({ icon = "x", size = 24, transparent = true, parent = card,
            onClick = function() entry.dismiss() end })
        closeBtn.instance.AnchorPoint = Vector2.new(1, 0); closeBtn.instance.Position = UDim2.new(1, 4, 0, -2)

        local removed = false
        local fillTween
        onStackToggle = function(open)
            if not mobile then
                local extra = open and 172 or 0
                tween(card, .28, { Size = UDim2.new(1, extra, 0, 0), Position = UDim2.new(0, -extra, 0, 0) })
            end
            if not fillTween or removed then return end
            if open then fillTween:Pause() else fillTween:Play() end
        end
        local function fitSlot(t)
            local h = card.AbsoluteSize.Y + GAP
            if t and t > 0 then tween(slot, t, { Size = UDim2.new(1, 0, 0, h) }) else slot.Size = UDim2.new(1, 0, 0, h) end
        end
        card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if not removed then fitSlot(0) end end)

        function entry.dismiss(immediate)
            if removed then return end
            removed = true
            for i, e in ipairs(toastState.entries) do if e == entry then table.remove(toastState.entries, i) break end end
            if fillTween then pcall(function() fillTween:Pause() end) end
            if immediate then slot:Destroy() return end
            fadeTree(card, false, .18)
            tween(cardStroke, .18, { Transparency = 1 })
            tween(card, .24, { BackgroundTransparency = 1,
                Position = mobile and UDim2.new(0, 0, 0, -16) or UDim2.new(0, 48, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(.16, function() tween(slot, .26, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut) end)
            task.delay(.46, function() pcall(function() slot:Destroy() end) end)
        end
        table.insert(toastState.entries, entry)

        fadeTree(card, false, 0); card.BackgroundTransparency = 1; cardStroke.Transparency = 1
        task.defer(function()
            if removed then return end
            fitSlot(.26)
            tween(card, .34, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0 })
            tween(cardStroke, .3, { Transparency = 0 })
            fadeTree(card, true, .26)
            if dur > 0 then
                fillTween = TS:Create(fill, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
                fillTween:Play()
            end
        end)
        local paused, remaining, startedAt = false, dur, os.clock()
        card.MouseEnter:Connect(function()
            if removed or dur <= 0 or paused then return end
            paused = true
            remaining = math.max(0, remaining - (os.clock() - startedAt))
            if fillTween then fillTween:Pause() end
        end)
        card.MouseLeave:Connect(function()
            if removed or not paused then return end
            paused = false
            startedAt = os.clock()
            if fillTween then fillTween:Play() end
        end)
        if dur > 0 then
            task.spawn(function()
                while not removed do
                    task.wait(0.1)
                    if not paused and not stackOpen and os.clock() - startedAt >= remaining then entry.dismiss() break end
                end
            end)
        end
        return entry
    end

    return UI
end)
 
UIK = LPUI({
    bg = THEME_BG, text = THEME_TEXT, accent = THEME_ACCENT,
    bg2 = themeColor(THEME_X.bg2, nil), accent2 = themeColor(THEME_X.accent2, nil),
    success = themeColor(THEME_X.success, nil), warning = themeColor(THEME_X.warning, nil), danger = themeColor(THEME_X.danger, nil),
    angle = tonumber(THEME_X.angle), radius = tonumber(THEME_X.radius), icon = THEME_X.icon,
})

 
 
local function drawCloseGlyph(button)
    button.Text = ""
    for _, angle in ipairs({ 45, -45 }) do
        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.new(0.5, 0, 0.5, 0)
        bar.Size = UDim2.new(0, 12, 0, 2)
        bar.Rotation = angle
        bar.BackgroundColor3 = button.TextColor3
        bar.BorderSizePixel = 0
        bar.Parent = button
    end
end

local CHAT_ACCENT = THEME_ACCENT or UIK.T.accent

local function chatBuildPanel()
    if CHAT.panel and CHAT.panel.Parent then return CHAT.panel end
    local parentGui = getGuiParent()
    if not parentGui then return nil end
    cleanupExistingGui("LuaProtectOwnerChat")
    local T = UIK.T
    local mobile = UIK.isMobile()

    local screenGui = UIK.Screen("LuaProtectOwnerChat", 45, parentGui)
    local panel = UIK.new("Frame", {
        Name = "Panel", BackgroundColor3 = UIK.T.bg2 and Color3.new(1, 1, 1) or T.bg, BorderSizePixel = 0, Visible = false, Active = true,
        AnchorPoint = mobile and Vector2.new(.5, 1) or Vector2.new(1, 1),
        Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(1, -16, 1, -16),
        Size = mobile and UDim2.new(1, -16, .7, 0) or UDim2.new(0, 360, 0, 460),
        Parent = screenGui,
    })
    UIK.new("UISizeConstraint", { MaxSize = Vector2.new(640, 560), Parent = panel })
    UIK.corner(panel, T.radius + 4)
    if T.bg2 then UIK.gradient(panel, T.bg, T.bg2) end
    UIK.stroke(panel, T.line)

    local header = UIK.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), Parent = panel })
    UIK.pad(header, 0, 12, 0, 20)
    local title = UIK.Text({ text = tostring(label or "LuaProtect"), size = 15, weight = "medium", wrap = false, parent = header })
    title.Position = UDim2.new(0, 0, 0, 14); title.Size = UDim2.new(1, -48, 0, 18)
    title.AutomaticSize = Enum.AutomaticSize.None; title.TextTruncate = Enum.TextTruncate.AtEnd
    local subtitle = UIK.Text({ text = "Chat with the owner, kept for 7 days", size = 12, color = T.faint, parent = header })
    subtitle.Position = UDim2.new(0, 0, 0, 36); subtitle.Size = UDim2.new(1, -48, 0, 0)
    local closeBtn = UIK.IconButton({ icon = "x", transparent = true, size = 32, parent = header,
        onClick = function() pcall(function() CHAT.close() end) end })
    closeBtn.instance.AnchorPoint = Vector2.new(1, .5); closeBtn.instance.Position = UDim2.new(1, 0, .5, 0)
    UIK.Divider({ parent = panel }).Position = UDim2.new(0, 0, 0, 64)

    local scroller = UIK.new("ScrollingFrame", {
        Name = "Messages", BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 65), Size = UDim2.new(1, 0, 1, -65 - 92),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.lineStrong, Parent = panel,
    })
    UIK.pad(scroller, 16, 16, 16, 16)
    local listLayout = UIK.list(scroller, 8)
    local emptyLabel = UIK.Text({ text = "No messages yet. The owner sees what you write here", size = 13,
        color = T.faint, align = Enum.TextXAlignment.Center, order = -1, parent = scroller })
    emptyLabel.Name = "Empty"

    local status = UIK.Text({ text = "", size = 12, color = T.faint, parent = panel })
    status.Name = "Status"
    status.AnchorPoint = Vector2.new(0, 1); status.Position = UDim2.new(0, 16, 1, -68); status.Size = UDim2.new(1, -32, 0, 0)
    local composer = UIK.new("Frame", { Name = "Composer", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 68), Parent = panel })
    UIK.pad(composer, 12, 12, 12, 12)
    local input
    local function submit()
        local text = tostring(input.box.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return end
        if not CHAT.send then
            status.TextColor3 = T.danger
            status.Text = "Not connected yet, try again in a moment"
            return
        end
        input.box.Text = ""
        status.TextColor3 = T.faint
        status.Text = "Sending"
        pcall(CHAT.send, text)
    end
    input = UIK.Input({ placeholder = "Message", height = 44, parent = composer, onSubmit = function() submit() end })
    UIK.IconButton({ icon = "send", variant = "primary", size = 36, parent = input.trailing, onClick = submit })
    input.fitTrailing()
    liftAboveKeyboard(panel, input.box, panel.Position)

    CHAT.gui = screenGui
    CHAT.panel = panel
    CHAT.scroller = scroller
    CHAT.layout = listLayout
    CHAT.empty = emptyLabel
    CHAT.input = input.box
    CHAT.status = status
    CHAT.colors = { panel = T.bg, option = T.raised, muted = T.faint, white = T.text, danger = T.danger }
    return panel
end

local function chatAddBubble(from, body, at, id)
    if not (CHAT.scroller and CHAT.scroller.Parent) then return end
    if id and CHAT.seen[id] then return end
    if id then CHAT.seen[id] = true end
    if CHAT.empty then CHAT.empty.Visible = false end
    local T = UIK.T
    local owner = from == "owner"
    local row = UIK.new("Frame", {
        Name = owner and "OwnerMessage" or "PlayerMessage", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = CHAT.messageSerial or 0, Parent = CHAT.scroller,
    })
    CHAT.messageSerial = (CHAT.messageSerial or 0) + 1
    local rowLayout = UIK.list(row, 0, true, owner and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right)
    rowLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    local bubble = UIK.Text({ text = tostring(body or ""), size = 14, width = "auto", color = owner and T.text or T.bg, parent = row })
    bubble.BackgroundTransparency = 0
    bubble.BackgroundColor3 = owner and T.raised or T.text
    bubble.LineHeight = 1.25
    UIK.new("UISizeConstraint", { MaxSize = Vector2.new(260, 2000), Parent = bubble })
    UIK.corner(bubble, 12)
    UIK.pad(bubble, 8, 12, 8, 12)
    return bubble
end

CHAT.scrollToBottom = function()
    task.defer(function()
        if not (CHAT.scroller and CHAT.layout) then return end
        pcall(function()
            CHAT.scroller.CanvasPosition = Vector2.new(0, math.max(0, CHAT.layout.AbsoluteContentSize.Y - CHAT.scroller.AbsoluteSize.Y))
        end)
    end)
end

CHAT.hideLauncherDot = function()
    if CHAT.launcherDot then CHAT.launcherDot.Visible = false end
end

CHAT.showLauncher = function()
    if CHAT.launcher and CHAT.launcher.Parent then return end
    local parentGui = getGuiParent()
    if not parentGui then return end
    cleanupExistingGui("LuaProtectChatLauncher")
    local T = UIK.T
    local screenGui = UIK.Screen("LuaProtectChatLauncher", 44, parentGui)
    local btn = UIK.Button({ text = "Chat", icon = "chat", variant = "secondary", parent = screenGui,
        onClick = function() pcall(function() CHAT.openPanel(true) end) end })
    btn.instance.Name = "Launcher"
    btn.instance.AnchorPoint = Vector2.new(1, 1)
    btn.instance.Position = UDim2.new(1, -16, 1, -16)
    local dot = UIK.Dot(CHAT_ACCENT, btn.instance, 8)
    dot.Name = "Unread"
    dot.AnchorPoint = Vector2.new(.5, .5)
    dot.Position = UDim2.new(1, 14, 0, 2)  
    dot.Visible = false
    UIK.stroke(dot, T.bg, 0, 2)
    CHAT.launcher = screenGui
    CHAT.launcherDot = dot
end

CHAT.resetMessages = function()
    CHAT.seen = {}
    if CHAT.scroller then
        for _, child in ipairs(CHAT.scroller:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
    end
    if CHAT.empty then CHAT.empty.Visible = true end
end

CHAT.renderHistory = function(messages)
    CHAT.resetMessages()
    if type(messages) == "table" then
        for _, message in ipairs(messages) do
            if type(message) == "table" then
                chatAddBubble(message.from or message.sender, message.body, message.at or message.createdAt, message.id)
            end
        end
    end
    CHAT.scrollToBottom()
end

CHAT.onOwnerMessage = function(parsed)
    if CHAT.showLauncher then pcall(CHAT.showLauncher) end
    if not CHAT.open then pcall(function() CHAT.openPanel(false) end) end
    chatAddBubble("owner", parsed.body, parsed.at, parsed.id)
    if not CHAT.open then
        if CHAT.launcherDot then CHAT.launcherDot.Visible = true end
    else
        CHAT.hideLauncherDot()
        CHAT.scrollToBottom()
    end
end

CHAT.onSendResult = function(ok, message, parsed)
    if ok then
        chatAddBubble("player", parsed.body, parsed.at, parsed.id)
        if CHAT.status then
            CHAT.status.TextColor3 = CHAT.colors and CHAT.colors.muted or Color3.fromRGB(150, 150, 162)
            CHAT.status.Text = ""
        end
        CHAT.scrollToBottom()
    elseif CHAT.status then
        CHAT.status.TextColor3 = CHAT.colors and CHAT.colors.danger or Color3.fromRGB(248, 113, 113)
        CHAT.status.Text = tostring(message or "Could not send your message")
    end
end

CHAT.close = function()
    CHAT.open = false
    if CHAT.input then pcall(function() CHAT.input:ReleaseFocus() end) end
    local panel = CHAT.panel
    if not panel then return end
    local rest = panel.Position
    UIK.fadeTree(panel, false, .2)
    UIK.tween(panel, .2, { Position = rest + UDim2.new(0, 0, 0, 8), BackgroundTransparency = 1 })
    task.delay(.24, function()
        if CHAT.open then return end
        panel.Visible = false
        panel.Position = rest
        UIK.fadeTree(panel, true, 0)
    end)
end

Feedback = {}

function Feedback.close()
    local m = Feedback.modal
    Feedback.modal = nil
    Feedback.gui = nil
    Feedback.hint = nil
    Feedback.sendBtn = nil
    Feedback.comment = nil
    Feedback.callback = nil
    Feedback.busy = false
    Feedback.isOpen = false
    if m then pcall(m.close, "code") end
end

function Feedback.onResult(res)
    if type(res) ~= "table" then return end
    Feedback.busy = false
    local ok = res.ok == true
    local btn = Feedback.sendBtn
    if btn then pcall(btn.setLoading, false) end
    if ok then
        if btn then pcall(btn.flash, "Sent", "check", nil, 1.4) end
        if Feedback.hint then Feedback.hint.Text = "Thanks, your review was saved" end
        task.delay(1.4, function() pcall(Feedback.close) end)
    elseif Feedback.hint then
        Feedback.hint.TextColor3 = UIK.T.danger
        Feedback.hint.Text = tostring(res.message or "Could not send your review")
    end
    local callback = Feedback.callback
    Feedback.callback = nil
    if callback then pcall(callback, ok, res) end
end

 
 
function Feedback.onOfferResult(res)
    local queued = Feedback.queued
    Feedback.queued = nil
    if type(res) ~= "table" or res.allowed ~= true then
        Feedback.offerDenied = true
        Feedback.offerMessage = type(res) == "table" and res.message or nil
        return
    end
    Feedback.offerDenied = false
    if queued then pcall(Feedback.show, queued, true) end
end

function Feedback.show(opts, skipOfferCheck)
    opts = type(opts) == "table" and opts or {}
    if not skipOfferCheck and Feedback.requestOffer then
        if Feedback.offerDenied then return false, Feedback.offerMessage end
        if Feedback.queued then return true end
        Feedback.queued = opts
        local ok = pcall(Feedback.requestOffer)
        if not ok then
            Feedback.queued = nil
        else
             
             
            task.delay(6, function()
                if Feedback.queued == opts then
                    Feedback.queued = nil
                    pcall(Feedback.show, opts, true)
                end
            end)
            return true
        end
    end
    local parentGui = getGuiParent()
    if not parentGui then return false, "no GUI available" end
    if Feedback.isOpen then pcall(Feedback.close) end
    cleanupExistingGui("LuaProtectFeedback")

    local m = UIK.Modal({
        name = "LuaProtectFeedback", order = 36, parentGui = parentGui, icon = "star",
        title = tostring(opts.title or ((SCRIPT_NAME ~= "" and SCRIPT_NAME) or "Rate this script")),
        subtitle = tostring(opts.message or "Only the developer sees your review"),
        onClose = function(reason) if reason ~= "code" then pcall(Feedback.close) end end,
    })
    Feedback.modal = m
    Feedback.gui = m.gui
    Feedback.rating = 0
    Feedback.busy = false
    Feedback.isOpen = true

    UIK.Rating({ value = 0, size = 36, order = 1, parent = m.body, align = Enum.HorizontalAlignment.Left,
        onChange = function(v)
            Feedback.rating = v
            if Feedback.hint then Feedback.hint.Text = "" end
        end })
    local comment = UIK.Input({ placeholder = tostring(opts.placeholder or "Anything to add (optional)"), icon = "chat", order = 2, parent = m.body })
    m.watchKeyboard(comment.box)
    Feedback.comment = comment.box
    local hint = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 5, parent = m.body })
    Feedback.hint = hint

    Feedback.callback = type(opts.callback) == "function" and opts.callback or nil
    local serial = (Feedback.serial or 0) + 1
    Feedback.serial = serial

    local sendBtn
    sendBtn = UIK.Button({ text = "Send review", full = true, order = 3, parent = m.body, onClick = function()
        if Feedback.busy then return end
        hint.TextColor3 = UIK.T.faint
        if (Feedback.rating or 0) < 1 then hint.Text = "Pick a star rating first" return end
        if not Feedback.send then hint.Text = "You are not connected right now" return end
        Feedback.busy = true
        sendBtn.setLoading(true)
        hint.Text = ""
        local sent = pcall(Feedback.send, Feedback.rating, comment.box.Text)
        if not sent then
            Feedback.busy = false
            sendBtn.setLoading(false)
            hint.Text = "Could not send that, try again"
            return
        end
        task.delay(12, function()
            if Feedback.busy and Feedback.serial == serial then
                Feedback.busy = false
                if Feedback.sendBtn then pcall(Feedback.sendBtn.setLoading, false) end
                if Feedback.hint then Feedback.hint.Text = "No answer from the server, try again" end
            end
        end)
    end })
    Feedback.sendBtn = sendBtn
    UIK.Button({ text = "Maybe later", variant = "ghost", full = true, order = 4, parent = m.body,
        onClick = function() pcall(Feedback.close) end })
    m.show()
    return true
end

function Feedback.Request(self, options)
    if self ~= Feedback then options = self end
    return Feedback.show(options)
end
Feedback.request = Feedback.Request
Feedback.Open = Feedback.Request

CHAT.openPanel = function(focus)
    local panel = chatBuildPanel()
    if not panel then return end
    CHAT.open = true
    panel.Visible = true
    panel.BackgroundTransparency = 0.4
    UIK.tween(panel, 0.18, { BackgroundTransparency = 0 })
    if CHAT.status then CHAT.status.Text = "" end
    CHAT.hideLauncherDot()
    if not CHAT.historyRequested and CHAT.requestHistory then
        CHAT.historyRequested = true
        pcall(CHAT.requestHistory)
    end
    if focus and CHAT.input then
        pcall(function() CHAT.input:CaptureFocus() end)
    end
    CHAT.scrollToBottom()
end

local CONSOLE_TOAST_LIMIT = 4
local CONSOLE_TOAST_WIDTH = 340
local CONSOLE_TOAST_HEIGHT = 68
local CONSOLE_TOAST_MAX_TEXT = 1000
local consoleToastSerial = 0
local consoleToastEntries = {}
local recentConsoleOutput = {}


local consoleOutputStyle = (function(level)
    if level == "error" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect Error",
            accent = Color3.fromRGB(239, 68, 68),
            icon = "rbxassetid://10747384394",
            duration = 8
        }
    elseif level == "warning" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "Warning",
            accent = Color3.fromRGB(245, 158, 11),
            icon = "rbxassetid://10709753149",
            duration = 8
        }
    elseif level == "success" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect",
            accent = Color3.fromRGB(16, 185, 129),
            icon = "rbxassetid://10709790644",
            duration = 6
        }
    end
    return {
        title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect",
        accent = THEME_ACCENT or Color3.fromRGB(59, 130, 246),
        icon = "rbxassetid://10709752996",
        duration = 6
    }
end)

local trimConsoleOutput = (function(value)
    local text = tostring(value or ""):gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #text > CONSOLE_TOAST_MAX_TEXT then
        text = text:sub(1, CONSOLE_TOAST_MAX_TEXT - 3) .. "..."
    end
    return text
end)

local isConsoleError = (function(value)
    local text = string.lower(tostring(value or ""))
    local errorMarkers = {
        "error", "failed", "failure", "could not", "cannot", "invalid key",
        "banned", "refused", "rate limited", "superseded",
    }
    for _, marker in ipairs(errorMarkers) do
        if text:find(marker, 1, true) then return true end
    end
    return false
end)

local isConsoleSuccess = (function(value)
    local text = string.lower(tostring(value or ""))
    local successMarkers = {
        "connected", "authenticated", "success", "securely", "authorized", "loaded"
    }
    for _, marker in ipairs(successMarkers) do
        if text:find(marker, 1, true) then return true end
    end
    return false
end)

local removeConsoleToast = (function(entry, immediate)
    if not entry or entry.removed then return end
    entry.removed = true
    for index, activeEntry in ipairs(consoleToastEntries) do
        if activeEntry == entry then
            table.remove(consoleToastEntries, index)
            break
        end
    end
    if not entry.card or not entry.card.Parent then return end
    if immediate then
        entry.card:Destroy()
        return
    end
    local fadeInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    pcall(function()
        TweenService:Create(entry.card, fadeInfo, { BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0, 0) }):Play()
        if entry.stroke then TweenService:Create(entry.stroke, fadeInfo, { Transparency = 1 }):Play() end
        if entry.iconFrame then TweenService:Create(entry.iconFrame, fadeInfo, { BackgroundTransparency = 1 }):Play() end
        if entry.iconImg then TweenService:Create(entry.iconImg, fadeInfo, { ImageTransparency = 1 }):Play() end
        TweenService:Create(entry.title, fadeInfo, { TextTransparency = 1 }):Play()
        local messageTween = TweenService:Create(entry.message, fadeInfo, { TextTransparency = 1 })
        messageTween:Play()
        messageTween.Completed:Connect(function()
            if entry.card then entry.card:Destroy() end
        end)
    end)
end)

local DISABLE_NOTIFICATIONS = (_CFG.DISABLE_NOTIFICATIONS ~= nil and tonumber(_CFG.DISABLE_NOTIFICATIONS) == 1) or ({{DISABLE_NOTIFICATIONS}} == 1)

local showConsoleNotification = (function(level, message)
    if DISABLE_NOTIFICATIONS and level ~= "error" then return end
    local plainText = trimConsoleOutput(message)
    local drawn = pcall(function()
        local text = trimConsoleOutput(message)
        if text == "" then return end
        local now = tick()
        local outputKey = tostring(level) .. ":" .. text
        if recentConsoleOutput[outputKey] and now - recentConsoleOutput[outputKey] < 1.5 then return end
        recentConsoleOutput[outputKey] = now
        for key, timestamp in pairs(recentConsoleOutput) do
            if now - timestamp > 8 then recentConsoleOutput[key] = nil end
        end
        local parentGui = getGuiParent()
        if not parentGui then error("no gui parent") end
        local style = consoleOutputStyle(level)
        UIK.toastLimit = CONSOLE_TOAST_LIMIT
        local detail
        if level == "error" then
            local first, rest = text:match("^([^\n]*)\n(.+)$")
            if first then text, detail = first, rest end
        end
        UIK.Toast({
            tone = (level == "error" and "danger") or (level == "warning" and "warning") or (level == "success" and "success") or "accent",
            title = style.title, text = text, detail = detail, parentGui = parentGui,
            duration = detail and math.max(style.duration, 12) or style.duration,
        })
    end)
     
     
    if not drawn and plainText ~= "" then
        pcall(function()
            LPX.svc("StarterGui"):SetCore("SendNotification", {
                Title = level == "error" and "LuaProtect error" or "LuaProtect",
                Text = plainText:sub(1, 240), Duration = 12,
            })
        end)
    end
end)

local function runnerWarn(message, forceError)
    local text = tostring(message or "")
    warn("[" .. label .. "] " .. text)
    local level = (forceError or isConsoleError(text)) and "error" or "warning"
    showConsoleNotification(level, text)
end
local waitWithCountdown
local linkPanel = nil
local DISCORD_BLURPLE = THEME_ACCENT or Color3.fromRGB(88, 101, 242)

local formatLinkCode = (function(code)
    code = tostring(code or "")
    if #code == 6 then return code:sub(1, 3) .. " " .. code:sub(4, 6) end
    return code
end)

local hideDiscordLinkPanel = (function(linked)
    local panel = linkPanel
    if not panel then return end
    linkPanel = nil
    panel.closed = true
    task.spawn(function()
        if linked then
            pcall(function()
                panel.modal.title.Text = "Discord linked"
                panel.message.Text = "Starting the script"
                panel.timer.Text = ""
                if panel.codeBox then panel.codeBox.set("Done") end
                if panel.submitBtn then panel.submitBtn.setLoading(false); panel.submitBtn.flash("Linked", "check", nil, 2) end
            end)
            task.wait(1.2)
        end
        pcall(panel.modal.close, "code")
    end)
end)

local showDiscordLinkPanel = (function(info, sendEvent)
    local enterMode = info and info.mode == "discord"
    local function requestNewCode() sendEvent({ event = "link_code_refresh" }) end
    local code = tostring(info and info.code or "")
    local expiresAt = os.clock() + (tonumber(info and info.expiresIn) or 300)
    local servers = {}
    if info and type(info.servers) == "table" then
        for _, name in ipairs(info.servers) do table.insert(servers, tostring(name)) end
    end
    if #servers == 0 and info and info.server then table.insert(servers, tostring(info.server)) end
    local whereText
    if #servers == 1 then
        whereText = "Use /link with this code in the " .. servers[1] .. " Discord server."
    elseif #servers > 1 then
        local last = table.remove(servers)
        whereText = "Use /link with this code in any of these Discord servers: " .. table.concat(servers, ", ") .. " or " .. last .. "."
    else
        whereText = "Use /link with this code in the script's Discord server."
    end
    if enterMode then
        whereText = whereText:gsub("^Use /link with this code in", "Run /link in"):gsub("%.$", "") .. ", then enter the code it gives you here."
    end

    if linkPanel and linkPanel.modal and linkPanel.modal.gui.Parent then
        linkPanel.message.Text = whereText
        if linkPanel.enterMode then return end
        linkPanel.code = code
        linkPanel.expiresAt = expiresAt
        linkPanel.refreshing = false
        if linkPanel.codeBox then linkPanel.codeBox.set(formatLinkCode(code), code) end
        return
    end

    pcall(function()
        local parentGui = getGuiParent()
        if not parentGui then return end
        cleanupExistingGui("LuaProtectDiscordLink")
        local m = UIK.Modal({
            name = "LuaProtectDiscordLink", order = 30, parentGui = parentGui, icon = "link",
            onClose = function(reason)
                if reason ~= "code" and linkPanel then
                    linkPanel.closed = true
                    linkPanel = nil
                end
            end,
            title = "Link your Discord to play", subtitle = (SCRIPT_NAME ~= "" and SCRIPT_NAME) or nil,
        })
        local panel = { modal = m, code = code, expiresAt = expiresAt, refreshing = false, closed = false, enterMode = enterMode }
        linkPanel = panel
        panel.message = UIK.Text({ text = whereText, size = 14, muted = true, order = 1, parent = m.body })
        panel.timer = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 5, parent = m.body })

        if enterMode then
            local input, btn
            local function submit()
                local entered = tostring(input.box.Text or ""):gsub("%s+", "")
                if not entered:match("^%d%d%d%d%d%d$") then
                    panel.timer.Text = "Enter the 6-digit code from /link"
                    input.setError(true)
                    task.delay(1, function() pcall(input.setError, false) end)
                    return
                end
                btn.setLoading(true)
                panel.timer.Text = "Checking the code"
                sendEvent({ event = "link_code_submit", code = entered })
            end
            input = UIK.Input({ placeholder = "000 000", icon = "key", mono = true, order = 2, parent = m.body,
                onSubmit = function() submit() end })
            m.watchKeyboard(input.box)
            btn = UIK.Button({ text = "Link account", iconRight = "arrowRight", full = true, order = 3, parent = m.body,
                onClick = function() submit() end })
            panel.submitBtn = btn
        else
            panel.codeBox = UIK.CodeBox({ label = "Link code", code = formatLinkCode(code), copyText = code, codeSize = 24, order = 2, parent = m.body })
        end

        local invite = info and info.invite and tostring(info.invite) or nil
        if invite and invite ~= "" then
            UIK.Button({ text = "Join the server", icon = "discord", variant = "secondary", full = true, order = 4, parent = m.body,
                onClick = function(b)
                    local copied = UIK.copy(invite)
                    UIK.open(invite)
                    b.flash(copied and "Invite copied" or "Opened", "check", nil, 1.5)
                end })
        end
        m.show()

        if not enterMode then task.spawn(function()
            while not panel.closed and m.gui.Parent do
                local left = math.max(0, math.floor(panel.expiresAt - os.clock()))
                if left > 0 then
                    panel.timer.Text = string.format("Code expires in %d:%02d", math.floor(left / 60), left % 60)
                elseif not panel.refreshing then
                    panel.refreshing = true
                    panel.timer.Text = "Code expired, getting a new one"
                    pcall(requestNewCode)
                end
                task.wait(1)
            end
        end) end
    end)
end)

local showDiscordLinkError = (function(message)
    local panel = linkPanel
    if not panel or not panel.enterMode then return end
    pcall(function()
        panel.timer.Text = tostring(message or "That code didn't work")
        if panel.submitBtn then panel.submitBtn.setLoading(false) end
    end)
end)
local function runnerPrint(message)
    local text = tostring(message or "")
    print("[" .. label .. "] " .. text)
    local level = isConsoleSuccess(text) and "success" or "info"
    showConsoleNotification(level, text)
end
local LP_RUNNER_T0 = os.clock()
local function inStartGrace() return (os.clock() - LP_RUNNER_T0) < 20 end
local function runnerQuiet(message)
    local text = tostring(message or "")
    if text == "" then return end
    if isConsoleError(text) then warn("[" .. label .. "] " .. text) end
    showConsoleNotification(isConsoleError(text) and "error" or "warning", text)
end
local function runnerLog(message)
    local text = tostring(message or "")
    if text ~= "" then warn("[" .. label .. "] " .. text) end
end
local sha256, FK, decryptXORNative, LP_BIND = lpRunCore([==[
-- This file was obfuscated with Centurion 26.5 | https://centurion.best

return select(1,function(h,s,Y,qT,GK,y,K,sV,O,W,I,f,P,B,fk,t,dt,N,a,H,S,qY,Re,b,i,g,iu,CX,v,R,G,Ed,e,_,k,C,Te,V,l,x,z,D,m,Q,L,n,J,j,u,T,Z,Pr,Yp,c,M,io,E,F,q,w,U,r,Hf,o,d,YS,A,p,X,VY,wZ,...)while true do if k<90 then if 35>k then k,a=88,T(z(j))else if 35~=k then k,j=166;else k,u=4;end;end;elseif k<166 then if k<110 then k,A=35;else j,k=R(A,r,D,L,C,F,O,p),90;end;else if 202>k then return a(iu,b,R,io,CX,g,YS,l,W,_,V,S,Yp,r,D,L,c,N,Hf,VY,X,GK,wZ,J,h,sV,C,z,B,w,F,Z,Y,K,fk,d,m,I,f,Pr,e,Re,s,y,E,i,H,G,qY,q,Q,x,qT,M,O,U,v,p,t,P,Ed,n,o,dt,Te,...)else k,A=110,b(u,l,W,D,w,F,E,Q)end;end;end;end)(buffer.readu16,select,coroutine.running,table.clone,buffer.readi32,setmetatable,coroutine.yield,buffer.readu32,table.create,bit32.extract,getmetatable,math.exp,task.defer,buffer.writef64,debug,table.remove,unpack,buffer.len,nil,string.format,bit32.rrotate,string.match,rawset,function(s,f,C,e,k,E,P,K,Z,F,G,x,I,W,H,a,N,Q,b,h,y,t,g,D,n)s=K(s,5)F=#s;Z,G,Q,W,H,a,N=e(F-(F+4)//5),0,{},259,85,84,49;g=H*H;D=g*H;n=D*H;for R=32,126 do Q[R]=(R-33-W)*N%H;end;for r=1,F,5 do I,b,h,y,t=P(s,r,r+4)if t then x=Q[y]*D+Q[t]*g+Q[b]+Q[h]*H+Q[I]*n;k(Z,G,f(x))else x=(Q[y]or a)*H+Q[I]*n+(Q[h]or a)*g+a+Q[b]*D;for T=0,F-r-1 do E(Z,G+T,C(x,24-T*8,8))end;end;G+=4;end;return Z;end,string.char,bit32.bor,[=[CTN|HXFn2nLRaRn06a(n*;ah+CD`/Zu.1,fNQ%lF%'Ik\B=FDn^6J:n+CGLn:'aL%2DHSDhUE8E!Uj'$ZhL8L3(K14E9)QGZCc9Gs+$5Gt.$OG6\EENZ&NcsY"b8hCAK\N1USqh^kYeseg"2NI<8SN2#eQG!Vd04=E2)Gi]',45!qPZD3+S4,cHVhUp$(&j-B74n768o80[AhE2@oc\Z;fo[/[6oR,+o`sZH7&Mg!&n#=a=\t/M$\To3Gj>XIHhV\q7NDWi\N$#PWE7a+gsKJ<dsl6"h4*;Ka&?PgE%l2iUoi'jDG-d2q&[Bt_-\>1Bo,DAufTu8ntCjnD'XPMA-,9G.4F$2ahYSpW4^]P[nO#a=nK]kcn[Mk?j;p;h8+A#+X]f*trO@su4^taV9NKq&R*Z*3X]f*tr1OsA-B,h_oU)!\t2jnDo4TM3tsjnD&4Igm%nUOc4ML2!@5VVO-BUe6%F2ONG/>N/&9e@ec\Z;f4,0H"91uP;o.1A`4?<qLNGi#^-D(\2e:$.snn]0qjoDc=2.7@1L`'RM@08TW@uN3f@lI32/Lk[>4KubcN?8Sqh17p-4`db+N?=iUNhUi0NDZi@N-e2:NL8#SPhh\%mUo1P4r^bi4[(2L4DI2Jo,Z+54jhqe4FTLN[>$[S4YaL*U'i:u&NIgm%lhO#G1MGI4eFWp4,"W`aKI+[S"AHsh:?Vk4K__f;YZg;N'(#>9V32HoKIA``UBA14>(27n1=a=\<T,)%;[&(q::>h@5%!(Zlu/0N-4^1B#`54;u[\+!O_Y+aKTQoB%jC2SsB<q@I[XdZ=XP+caf5%nIURkZJ+/043EL%;pMM6(phG%4+7L=&n[Us\0d-pa/^jEh,j@@4(Iqto.*_V%,:H(Na+W247p',X]f*tr(fs[-WdM(-#9^g4bZ2"`n@H"GiA%FnYTa=\Ic3A%etG^j$g#J4FC1Ll<fGJNR/iUh=uY;We\G;Upgg3o2aE;ZSBjXG^OdY-<7Z4-^#KsU9i$.48I27'kQgm-M@GC4$uqL479i(%3,O:&Dq\9NW2N74,pbN4mPSZ\_X3r\cc3A`a^hb-j4"5K@qF0-Xp"Dhc"?2N81#)+/l6Aou/AuNWu89hKbpn1Rp87pga_'G^OdY&W;B,9NKq&4MZq6Nf_Ua46Sfk%:2ONoA`jo46.IP;3NgPG8#NOXbF1`4#OP24[06#4NSqqhKUFq*o:_@6>pb,gX?@?>^26O3W_/s>KaIcW6H'Ie;i-](.R%\],q6Ee(qP7],q6Ee6Ca[W6H'IetmPr(2X%BJl?<H#.m/R>8aIc]V_6$e>'PQe/mPJD&'tAW@<Jqei9PrW@<Jqei9PrQG(+-($R%\W6H'Ie\Sh/^bng4U8P$W]e)f6_k+&+J,!3TQ6'HfsjZ"hlR]@2se&"&2s*85NNq#Er)-4'lWJ9S8cF9ANXeWM'Q_g-4H(qaoWN[64e7LSa1I+[-M\1Bol,$`oWJn:'"PMA4`"2"4-jT:t%jnD%-IEet*/nD4Y.bN4mPSZ%G2G.n\`QT`A8-#fmn`'r)pG7\h\c<U<VSq$mS5FlL;-2ZcM$tB0`)QGBhXPtB!c<UBpEJfsTXZZq&HT-uM0IB^k"f'>mgB@r/?gtFjnDo(CA5uEUH>&AIt_4uoq!4?_HMpb:+S;,NgPo1`[6@Id:AoTc*-4g8L>oZO6=n8tkj\_,MnnF;d@n6Za>n$CGL;S+g,&5r3c@fD3!hVfO;@Rdpk%?M&MZjag#-'5Gnj.]<F@F63PZh3IA5\+!GQf2.UMardUQu4Xip)9_'a==nkm[K#e@ruuE9WI[VX!'f4&%8/r0kC0J`3\6#K!$mTtR6D)ghT>YXutC)^TbbjZ,J_t>)#;UglR,TU7+[oaK\qJOKm@d$)S>3<o$1;ZC@"Mb0o8#PD*oL^!IQ[$idn8(VS]"^kh1+5ek*84j&'CCq<H8""s:Dp`L`C\*a5]&,s`r_//eF8=1a<oa1ekXRqpm]g\uc'8/:6;5miF"d&=b3!-YFt2?m2rrg1dN@ToV:<3^"RgTdln+1)7$hUb;o4W/?965TGP%3^2T&04!"=-6L#AO3im0AS8NF%Af9k6;FJ1@L_lRn'/>f-P9gYd<?=f]Mp;"S0].GqPmGtF=C28JidK)1?UgW5D](Wi(A=J]$P9'-mA8HrZ0o$F/Ll3C>BXM9_L!WQoi!IS=^5cHR+.,MHL3$rB_m?P4lT^"']EH5L2(sZNl!c\=C\%X(_'>GLM78Z*BEd#KpVNLHe&Asbt1o<;IRs2ea"hQK%E/_\WXg@9PQLOW8Q^bs>G_S>a.Fh8.XJ&d[^fq;.i/>3!\o]1@,^*c@s-8O'-q,([309Duk$bD.CuL6]EpBXea)i@7n0tkt8k%QNU?KX8k*XY`Ch6u-u1^@')AQMkeXL$)jbSAkb%WLX8.`7)9YmhHp#d6r$;)Adt4JkNTUSaU=0nlJppRlBP7k4_CR:<!-?X^f.&dK>!<>9aH-XpY^`Z0fZfn!r).+K@h:SL48sMS\UPG@]p%cfom8RK-Xed8f:(]%V`qb7]ud>oV2CJRbF.@j0>@oq:4T7V(X+,^oU"W/D&8s^LOiB-:L(U-RH)tG&AFOKS#H'33l>%.>)-9D#mLG?LB9U]""hR&%\\4Ta@VQEK`cd!Y^'<nP"E+lEeT4l9rtj[Gpup0u5]#GEoTgnS6LD-E3Jjf`%b<i11I"kVSN3$I+BT-`=@K4O]po+#_&l$t&'>6%5A7-K3YU6!tLt;",U=,Qtqm>I,i'/9+ri'W<"3lc-BTap-^4gW>T`Dbe:BU5[Q;p>51'O@*Z:WN0(*q%jtgsZ.&$X#C=bpNCPp_oQ0QfC;.5t3k2cVBK]I!/%T+ti/N*L_^^b[1W<*]"b<;iS'chFsOOJ-tV1@!D@-;tk0F4Oe3!o^GbPQ6c.Surg@>uhe1FaMGMq9?"<II=t=l'Z\/6Yqsf5e:'>*hCB:I4FSGg)M-0H':\]-TKB=[X5&T-j_l-$PM"+TR;_^#I\X_Bke*<]lH<9;V>$S#%fM`4(&//)[Ls>cH]ft+/IkSFtQ;-!ut$k_TUf]7H$[$uBq@)flT@&eG.?p^fUb^']RD#;K$`.U!0,MW6Ng=[cEZVLt8>4[0"/q5Ao2aMenQ:*#]I_]!9'2GV4-"HcM%.XS6:E^<tCDc=__^1Cm19\"HVXW5t29!>hj"=\^*'V9B+XM/D70^!.\CBB?$)?C7Gak-PR(s119i'hA6nmdq-plnF>Dcr:,f>Xirngr8t#dUge4s4,.OEIU`fjigdGG])0nXp9##_$?";TAfLdlI#dR8:Yc5'$E?ZU67o)!5f8#hZKd*Z,AniQrNQd7ke+RJKJT=F",c@&<#%U3>AuTeFQh3>74LDMriBaWAp3eJ7B`9hNVR8uDi),47.fO^gV(G!NbZA_dSbMVP57(%cXu\(T[=Lt>Gj7t#mYI>_0oaZ&6S\NB*P$]]/DU/9'3=0).Qi$%'"$^86&4KG7D_t`AbSNFumHapY9p`9(^djL>IWq*i%P3,)cd>c8Sk=>R+m5k-i,W)>i*oBtecY&g?qU9]4,>Eup`]Y_]Z<MG\iFGo`cQH4RZ$GO$<1%=POrKaMtp[IgidQ0sN>_TA[Lc-d"Ue+>d2[G\AQsi%D@S=_$tFHlmYsiLrX#u*tFrdn8HE<k=lgA$A1:3!N'8*rn\:YS:C7K(SGQUST+)o\h$$8!IfA(]l(j/T#DlE?.e98`DIdVEDQbu@GX);d$=;"QMK9>ci\W2ohgQ=5tp954S3Xk7P:n"8"#Kj]2RdL5&A2#X(MnDrQGJ_GJgI/FthSF=IJ.5Kt<HVZFk;1$[99Nb]f-pDOe=k3,h5ed]YV8gd`T@DTdlIn)Qf&rcUGm>3pO`d;pI`?6F3TYnHA10[:W/)]3Bn;hb[F6[qB?Ip=^2"W#=k<ELD!k`]:uT:HB5+:WIZoQ(^WL&?Cem6YgW@ku6hD6ZF4a%><QF.:j#skoPg^)7UsqN3SK'(Ah#N6-ErI@[WTICZ'8BhGWkc$"H8(g.OIq9^X=goEBrhZc"QCo9b<)+*J&+,4!"K!OZ2p3i?;=]A]8_AV7dYckO\+`1*'cdF*$L-7OK%q`!m$H-m#2A:JB!bM5.6LSI/=pNA1?U/jV"O2CCa/].`q&*8i,V4@"s4<H&qu8K6'fBEnW@"I=eSi?ul]CnZ!\J>0LGnBi$!\&*/CHm\QPuAKfRa.%^<Nbn[L!RFWc^SHdXiO!0M_]#;1Zc&$5A;;K>('6%eX@[nish1:nnVRA4^e-IZO[Uqo3E&M&&%,f(3uMg4QI1e':GNS+[_$G+p,Mt+Yrl3*K")UhhqoTH)Lr,NA[+8_=3&Ymk[h4C1_#]G`-#.["-=38OOt<A$b@Uki:.%cQB:/1j.ar&#Hq(9u1ALqr&"s]$kn)js%:lRJ7l'C/_P`_H7IS5rh41;s:=LM^l`?/qCL($HBc_lLrqcH9Uo#`!(B1lh;^-1AqQjIt&PnK2L8b.a1C*UiZt(%XP$ZW'Y3u/i1YPuf1!m9/TUBKP'jcft"Rb/`c-<X*n%=(7Kfirh=Riq+W"B[Vp4KJq@Lb!lHdLVAh,qo@$WNWY#cRUH<5O=kX-jd9d'&jGAN!oOJd_`H#a@;5B7+Gi`1KFMCQ'q7G,_XDK#dgI!q)n@cns&S!o_8VKJ\+D1IGf4Q*4/rA2Zj1'<CZ4-7*cE\gHC-VfUaBECh'6@8S/+'[mk0V0e=X5#&do"W.RI)oG;?ngIK6gANtt#H`khQR]e9W;?tI/U`XR?k>a(Y@5CCe2@I5H<2Ch+\ABg29uN<$i1Ft<S*)721hn:+:Uf+)np,VX;9@:+j=>^T7$12k6la&Ln;f%C;+r*0>\E/M[_#^Z[&bjT*`E&UKk"8,\?&kbb,!t,h"OHZ5El/q^@4FNYUc,<qh_d<1L4&:Ifcsgb\`f6.BDhcpGQq#+57_E]clL)'*"l.b:HS]Cc9=a*<h'fnj.6J2.RU:%tN0\2acRd80Kmgr[<?U49u9mWYD`<uNnmekiK.I*u]Y/V7qTo6AC9^$*cKbl+fi"84@Yqg0rU"`du/Q/6ch>%A>Y1MW(e7IJH1G$i0S)Qei;IUZJS1Sp[Tf_BcIb,\&`:Kt:2j-Y<h2]UWgpXXl)R".M^FJgSnbBNj89&7aDH:.7'i+mjh&]U7N-/B>UX7Tg!U!*ml?2EcAg,>adk3fg**;)<]j^(pEZWb09ELSZ0.UFW2q)_PU?:.XUtZ=^H`D8oUttVp5G:n>[_I:fGTP/2lgQL\"S;uf)p_N/IGV=.nZ;d0T7OB\=^DJUilSB;D"379Gm'PR>4l=&S*-b&3;h1IXU-Q=!<td+I4a+]1FpjIO+4_0<9T:_4>^cM&=B=tMH4l+Bi\#ZqL`$lsIR%R.1D0l7^C_&0k1:<Lq[Il):G]]a)*gt3:9(^#SZ'Wm2Ha%9Ytl)g\MOPnK>XL\_q0hF<YN=2r^p!5b2a=3%REP#jKeCt:V$=:gCWo`$pr'*R2!/KLZKha%ZAB#"6QhPKcNQr3t87pqtj3-&TnPK0hhG%aErq79u,H+h$LbCjUH06Fdj-$tQ4A9\5c:(bSC`=l)@o^8bio)Z.N6EIiQ=WWITp?b:!ZESc<d>k=L&>;e?'*LT1H#AnFo:FUY<Y^64D5EC&Wn$u-9qc)QcZC5q'ndH*Hrb(U;#5)e3sJds))H[%uk-^..Crsgec\_4M>_\&ToUoe"[(d,FfCH=f=hiMA(X+P0-h>l>Oe+sgtI4BrfOFcj<83a2C7[Cl&J#jdl`Pm#h:pk+O=gl^$?Dgg!cu?pu-YjWn9*=9dUj2r=sHV_,>&0b:8!^("3MCet1?5P9a2jpc[RM4Y7G;4lfXSP[qY2!&6?KPf8HL&L,\$_OU2o:p]Oua'6!S+!i)mNfn#^]/qt0;]R^#jQ2(EH:PG[$6'sRL9n[fIPgX">,UX<=Uh<q>2f@7idZ[Y%W,VB+h4SX7T5aVC(=r]Km$/>k*nN6*2o;'e@DcB.*QL=p3cs>#Rg;S!rS(Y9(m)t2WQLDKnJefUY:.[M`@lpKY"+T'5g$?V]%,+21/_p/fmt:0p!+DK"VA$o$\S;&Q+,/SIP7(o8Dtr^ZgF*<FIPu8HWY&<'[VA(q@U%O(&.2/=GTIO^#HJt5uIPndGV>9o5A="'JVQZMa<m3p1uJE"8]>/YJ$ugCkS*mK[+PH\/9D6JAH'F\0T74MUW0[B8OaT+k<5F2j+tf)+1'pLDF>%]Ap:2kt@V<S]8+f!W^XM+?+IG`1PRjMh8mK3>Kq2ccAcl%HR#NYS*KfZ0^GC4h1//!Z!0:_dJ3m&/A-/GYZCdLXWVE=g]rB2Ut'$FW9WL!h\ep$M>0oJa$aWBaJRSe!3$O0/>!Dea74\Q*GB`X&3?dL%VqmZk4a*\-GG"bbcB[i)6@JFT@4E.C7^K9mVaHu#4UV-3r]r[?B'8BkMK86(Yd*'6Tf1Gp+.pRf)X`Z93$j/dG1;Ffp.jXgdcRK66#G-WR.OtR_TB_Ji&%/Ar'3BY2h1mD3tM$WM+l[jGl^2oW[Ck0dbm[n6WM+DZ7&e4FF/ZL\(QDh;7!;ogs%:CWDu*V@j=WWJ8RFto?9i.u-$)"om)BB)LIbmqT/Xh9F1B#kp#3U&15)tsNQGLOWQAH<IIZ(I;:6jTD2CjW0:(T$O,aaJ-G&4QG)g&":"L&rect@c.3+)I<1_u"Dr=oHN6b.K_tX>:(Z<=/s-u[\8fn@(DM.,i4<*cSB;Q:NT+jj0K;=_;3T%CmFhGm#GCE<tL6>dK]H@IG<J%;dQRQEhm:59J'4r&PD!#WacdQVnaTYG];,dj'bnX3eZ!)[5CAE$fWC`JT=FKVbhUS>%@f`iESXN/eW"/m?;NO+tpt3>$JT\qa1C^S!->qj%;:\heFC[3:j.,J_/UQLHii@,3XLG523/K8RtUAV,NjJWn*;=%\Hg1iRmOWY#6kN4V@qR;YnR'>:;7[JD$5>.8M>!V#$Qs4u:H>jf"(C49o'P85\gUkS$,,/KDjIXhl)M'=T[;Y[Spm2G[mAZdeu<FZlAhaQ\H/&0T$Qr/8OL<Eg\3'],.hnc-EC]0aMq6/7p,hTn>sO"VLf/Qf)q7Fj;]3TIm%;SmJR$Wi3m+'-=-o<cT8GiEKIPB//qeYGe^RI-IAm7E[*UMc#TlEQ;rJo0H='Y#46Qg%9n2'<\/!,J^9Dbe)4M^:8V1<@j7]FnSCN=S<hkL4LlWoC`O/XTnqq%`BtI,;_]hGCr\H<ML#C^,BcP2I0Z_W/'q:-sg84er[u&RnM[e>'+7>F-,W)rho#qig51+^>OLY*ahKo]Mti=)MK,.m=D[Za27>pc:,lS-(Vren'V"b(qArTr`"n'^W,Xb?^>D*"[jC^'bD!5d:G'0u=<lA,O>+9&hp&cQ_blSsUr`u/i;aVKg`>)bTg[S2j]V!rZ;/b<!EXE5LM&YUmVlBeq<nl0jr=d?<nS1<Zi!3P>7?1&`R;86Io*I\o\7hpLW#Xa%!IX`i9BQH4MtE+\T1-$J,RI,^aR;._,#HEV5!JA:p&`@=4^g0G%uNets&!".g)SqJ]$8$;uOqSl%'.u%"&VVYg*;!m3L]=Nf<C9)q:ssp(Bo7*7(Zc0Zi2l=pFVqBkfjhogM<KR,Nh7k9$S;3RSmIJh6i)G_QGF(SJZi#RDbT^(Q374-C^M8h@)NlHnh->Sj2+6(8306In07*Ta/Q67I/d",3N`N4B9hr>K9ap]2_t&c9KVXVKo4J,*/"P:Qomrj%Eu(2PZEJhk1/ok3#G@EbM\EmoBX_8Y]N.4Od$ZG]kPpP7D:#'-<BoB_+cRN3D*=0sP(J\,Ns$`2g#0QT'.QUh(dbn99OR@)jhND``3qJuHci,<n$jCLTl#JS%7N"/N[A3%t)s&J5Ae6e5KflXl4o.^P=Q3mTc_M+qfk^lSfR<+EHgOpe'W5Q:FS#ZPO]V@92G.3i/LK^]7V'$R^UN%fmiqr#[hfa<pT02mWo&]2mlFL4cKME8HeDD@hoi5,A+V*J**,oe9W(O51>!+4h:VZLW/iil3Mrt+m2TN,<EM7f[$d/47dW"#<#Z`+T9kin>a,BKs@2<8=@7EYfi1Cj(Lrb%KY/N3Q(R_r!`9]HB9c3m4Ke2"mQM*lcJ\[Y>QbB'j".37/qp-dG2f+X#13A%u-k;o-KlUm/5=1R[ZH8#uPcZb1Y(f,K6IoloU$C!,h,XdVV'(<-UsXh,>Z1tJQ3a_"8:ZS6GPsb]$0R:)$Vpu),F8<IY,:>oq**u?&4ej+<>#-e<Ejh\4IHU7")AiB3\X.oZunh$\-8d`sM!,"Yp@'j/M6t<]1:,ee$C':9FhmoH2=E(goW.Hk[0_R>P(S5HbGZj.)B-Q$L.WE['bUaQobY`CSd(V1;gs:k.[[t#]\nEVS=P%2$Fm,P#p4eCR+_\uA=Bk^PlGO/0L4tZd?]HIQro`2lL^9Flgn3ft[GLFWuFE&`j]1s1pe_(3Z@jaGsE1VcO9W`)I\6`5rQ3HEoe`Dhft81j1eEmq&45IhoPq'c*\QF^pb0Ne*U?_7Y=t2J,gip#)]Kdq2YC7TeB_Af]g,9E^nl0QpXlDi2^a:.C!@'qTqtE%tM0Nm::j4(L,r\[#9u@!><e_N:Y_LOlMuqc<HN-oq;##B!+tU6_u4OT:Bae%6\5-eG_7)41WPeBm/eBjNe'5V2@jC.d05s;0uN.<(#pjhEmS>K@^@"br#0?"'A$!-T:g?$u&Hq=4`/6$',WMc#J###\<Dj6*EL@iAsM&`]I1_;#'Yhi.FO._`0Iqg@M`+(T\^'66l$FHp7+CK+E/moe=.OKB@V$6oQ=G!4CZ+bTl"+$-flJ5OYI0BT?5b*/3_n8fF?;Wi-g!!`"#MRhfd.k'U28>.=;hIS&GF2^tC*2!?`6u/Qq@eW[Js4:A9!(7\bu<@L4V-.=eC2XdfLF&jmdk$I7Ndp5`7a!c*3/@Y[,`O9FY(dXGi.[ac'_Pb1l%qlk"eFoFQqkD]jJ/eD0e]>QLhTGS!GOiAC@.92XfuXo?]H;lu'Q?o:r/HGGuM5IHq9!D[$Cefe<F2CISB3_>2&lhad?YUP)cf?.bte+u(VZr4#Y_eHci/+lL#&K$(=\'*L]9i6`Ig(t]fOft@ntrZntmh$up/gEW$S;rMd?>Z)WNhk>6!N0ZqAPLqM"HVW("m@i]81T0j-e6KL`;*m7T1`'p\NN)W`ku]Tb!)5A:aAi/+Shr5jM!f1Zb\5s5\qf$Z.=ir&pkR+P=Db5^SRSn9rmL:McMba;cL1F93R<0`"0qQU1!Wr%Esl2(H#U.H20[7Om*;=j\,Kua.YDBTObCL6gEB:!n"[M;\Lc3D.?@/*(4FCMJ&/PMVjMS^Od327;kLgf9[l`o:5+[_.m!,ZTW*:"H+;15m&1>Wo,sT`,g*dI)>KcG431eFE0^_K")VS_R-Q%,oI\+Ih&i8oZtS;+glQE([%!=Ci&+Ih)8V?*GUqC/8*jl!BM"58BHE*5Oa/-K7r_6#9m2U5M7,1*l*<.1FWk5#='hYbLjgTD@6M(UUtpb-DiO\pK$Edm)Q:CDAV5fM@D+S>?,m"jb!B[aF%K/*MYuK43%^)\b_p*UTYOgnjE6o:TGK6(1Se.Tf2[GJ7B@r+8'gUQN0nn4]61ZQque`0GD8;25:U[(%C[P#/k,*UV#"I1W3Igg+iKi%,h\e8?KZ#Q(uN]NH>%)q*sl>hEj#!kX`Z,M):^m[Tu.:,NiHL(@)C6mGdhg?!':=r9*:&+<JEA;jZ@t[?J!!(7r>&+PY"p<4#2e7NYEhGU."t]e=-M8`HEJU?T@qmHDlqOcd`YP$S-HG;u#PQb9]TXMMZYc.Wh:Y$O<obX3mNB]\QDetX<]<;-.i*91f7fgIB&B+Yc%8<Og2BWc0;pLJg+n1aGZ5%@R*RCPGi%Fh/SrU9#kH=_^qG$F`VN7]F:?&mKu1_jFq()Rc'Q34jm_Huo6)/r1-8VhoB@:00)#?c`KPp_%"oq5#r,+r.VOU?-!7g5<.J^iiK[ge[c9$g_G0.^'YdT(l<5ob&\MVREeV_WC54Fk!c%b_"F\D?SsK).oWJ'W@i-%rUP4*.3L9Q87cGq5IMgAHjo,q=i[+"=G,hNW`5<hY)N1&MuPmn6W#R5muiOD"Ri8eCAQYUcJDA<%1[Eik:/o_Si=DYe[cBWl<QG$.m4_OIk3jV!T;"VJln.fId'brb`dlEYF(*;GV8U$9kbe5h@7CdqS^cY,X`F3-+)sg\]RJ/$&XDn=Df9P;#[\S%6Vj%MeXOUMSF'`LI";CJn'S"9,-f9-ZX3dM@Uf2l*'p\n[Shdf8mtlQ,fIhAN[=nZNh/+9/;s!T)e'$bC>HAb\JJpF5PMa(76mX,es_#LeiJ)WW+>;^c1E.kW9-DCB8Bjb\?4[:eq*g`D`C,!HA*GLAD$o=7r)irLq:U481A;%D12m/;'"%:4m>Ib:PK$X+U=6A7nu?dO<R1J=*SqB3M(dF3cMpuP]kkf_"_-@>-&R0k>i0Rg2+i>9B+=L=/?@@aS%nVK1'RTKhkj!D4IDL8&=CVP:<4t\&pi3pi1Qj*]Gr'SOoX(p&UH0R&T7(E=7Fcmh,s4]<f]")WE#.!B&Pn@Nj+&4o<JsMS^,tpI]6B$%jlDM;b3Z7O]5*CPko(Nos,+MiL(K!?U:sL>156G-`B31'OM96EpT?5N>k,B[>J'-FQW@@][r4H2L2DCWQ6Wm3%Ua6MAC,Un<jI%[ncHESb'rr7C1_tH/\Am<"c;2E1N7@[L5V+mT"Y=i@DQ=%CFk!qD6[j+L>]>?q$q3kqZ>EeHIj5Qi5P-c*.hp?k3pKI.L42G[8nrCm3XW!u^KuBI<&t(*:72[>Irc:#A:*\"B0a\i;h5qKN9:"$u8ja-[liO&5=<,eF&W?7PD8hROY$(jbTE-.*?OW,$](Q(U-/sJW`G0Z2sOa$+VO`VCG/[QFZrgA3ktYR7mbI'1u<q+UHGR6(:E**ob+?!d*2D`)JFZ>N/OYA>-U!>YH#BN_Q(VEu$`?\:+2t.%iZt9UCM-LEj\fUj7-b?U,Dr<K;2_NGiH8o7/UQBDo6<-aU3lcg"QQiaV9-CQnhfFKV)uO$2Q7<_V`cp^'*N"YDj&6Y6E#%#AnFI#1-=uMcI0Eps@ao)U_Kn.ucaB9RA#XcLE,*Mg3%f/E=Uoh>RVeKJ2jA1ru44)"Dj*NN-Uarr3mf,UL4#upSlc;0VXb`1_ZNnBn%AEWe@L-#>*!$tU*uNE%9(Wpi$g@[+O^%Dj5#F&`5B;E&C[K\CPA$PUbYh><)6E[qVK2.X)9fcPZO%V9T^YZ"iuH?qb95B_TWSH-U10u(J+ll;(adHL3ee5=p5fYan2:j4.gVGMufU?Ke]&E;_gT3A)<5nos,]u(rV\u`<350%<FO#Sul=/+JPfQDD0BI$/'N*2YSB-i\_f>'$_tVJL"rrBn=2&m#TJ7bi>S^P)PeRGq*#nB#/S,fri-k7V4N)aRlhjMoqG_*rI1)ma!6K1s1M)=ojmi3?M@699G?Kp@soaNL_0HkVK[].CJVRJJrf6K'"tJ+Z,T,]*UHT;G/0I.>")9S9)^***t]%-U_G>o;N+A^S*I26.eXqbTTlm:K*`hFVK`O44'&d*dF<M3^Q0">BKDR8:*2JT"o4YB:S#3r,SYdko=l,*NRs:AkR;WdeEEDms5<s3ghFEt\E^C([k_n0eYY!(#A^Oui.qDA.HWsIOE0Vq[BYGL]V+[ZfJgkZOTo-&UK2n'.5XTZOfGqITA+d-bV=PkLN/Jt@2j.qSXhd(Nq9.p^rhBNI4dppOr@Q&mdIl82ueXqoft2Rl.*?_1@8\N7:(hIN$Fh7^rnrFF!<e$G;<!;qO]/uU!LfV('ih,0<"O!E>eVA`uW3XAEQPaf]ViE*:l\cub"WJNR5mD\U2$_TX9O=mj=%;>W"p_'g?^fmW_,tk)u6A[HTCaJ[;HN)HPrQZ!f]_X%W@_Y66B&o<_[EnUcBX[b93"Plbg5-kKY,D_l>f7X^S#!!fJ8PJj;[C^_p8>XqPAP^-mI+m.^K8mYJinb94BP!filBoY>rj9A=*3?UPW23</VBla%jEli[KYg>!0aiE?T1:sXtL/\dtP)[3d;JIldP,nZ6<Bu1BC6PB-Ar'PpP=s7[H@K@+ZIs1^KXG#;]Lp1QY*TdbAL=BOACk0u1+M&JV<i6mXftm%aK)j[:3e#.``iV'-Nmi7\m/\graEh*>lj,\l=I\Sn-BlQ^&/,FE:=KJ$_>>F,GH5Z]7C$H(jg:gg(u<[C!GOe+k?Acs.[`>G"Q"[2ja>0f<6c(P4%4"]Nh,RhnMN`8+r`i>L[6PqqA?c4B3.mpMO/%A+!L]W&bKlnhSG+_a2"q\cT,p1>J>e$-0`<AQOZQg94^bi<FtJq^B:_XDcD@(eE'2=LK9$O$=b8(.<HVq>O4BWJYKlpg_2Sd\e#&LM#EpJ;MU!=3!dF2f&]dYHTA*E]8ieH33VlQ-@M9M\R,9lebk*EF/oL*lT.fg.&9lp,*=*jb$7j5%S't/mL0Hq`.G:8^:g6T7e@:J6/'jQu:W-ge4tr;tQ4DOS"B20cm(M7fAY^<4%*kb`.`0jBN\<&'2Hk)=B_Z;t\4eu?YnEigZOi$&lh;)@jo3V[KFue&1>_%GAmE+18)B]60/FeCIYSfm6>"QZ"B7t2Y9`)N$N4iIP[qttU[4uYR6<lC`:cGXV\"+qJk)%<AurX$P=ZMsq^(ipAF`=g2Jj\^Ub`:TKD1Uq>VN"-m:Vj)s[rPal"sUn3ke#VA,PYl.TU_DaT_bo%HQr[ZTX7Gcmj*@&C;OmV(uk?mrqNF=EJYIW[AK/Sm6K]30%^4Dpe:Ou>"mtCYJ0HSWk:A3euc+3V+Oh9n^Q*kD)_<FLV.3NU,Ti5sN5A%+l9!eg>X/SC(VZ&j2:2=atL0NV[gJ&JqjdqOcW>Y3J:lIj&JIU2T-pbNq3%iJt@*#&)dn`o:6A0s.-`)IOVXd[8['e3D5`43fpHU?GEr`5r3>UGh]Y(&EDS*u5KaP6aiHM7>pU5:ou.A8Fns`?G!!YTM%W[BtcSfN^W\U*-a'--6Qk:+$<;PH0t]G;t"8i]=Do>i,[`aX>%M_jOMG0UQ%5A`:NI2/59DM9bepgo^^dn,lK^#M=\;Q)t9DiiK#>kEcM0er#]g%I;U:"E%Y?XM(R3]^>/C2kg\!oOFl=fKgI'pTp_T#-dd:5=iCEs\h`VY'%PddL2REJM!a_\XXr8MgiMa>0JkrLD%M8!Yb3VdPO)cU:oZrD\lD7j?Enn^BP3c0i\dqGr->MUVW_IU(gCO2bmHFUFA,fPrn&K$AloE@Q$-AabQ&bh.%be>=)H=r"8U,M2Hod2I!#&]&8EQ9n*eRF`pH@Ad1aqobmNMcdph*C"@ZtkC'o29N!+ho@5P,e-Xc=Vt(I-i>1*\*UPD[?f`DN;$I+bpkXY,BTSRi&)Z---_u&$!-^J=Y6=5=r0[+C]a&&[SsEkouS)'-*$LfOlU^>T^;rJ[4Abj[N<=+t[VPH'ZY(rQ>`ZbOZ_G(38D=IpuSK5Dg7'H9aT]`1M+_eXbM*NHYU*#sQ([0bK)E(i[p[qGFZTHPA/l9?,?1[$)1(@C:ci_V)W@QW]heSonNsfSFM9RjTa:tJMMHhZHG[f@r6%sWa%!%_F?b.I+CNqs5?.Zm!#pkQYFqS)>SNNC>5jYK7;6C$hJ76H/?8q;@;4.rk-3q('%$pVVT5RdtdnVbD`/r;qeFAdMUMD7AM5XLQ\[u;8/*[<_1JjV;M&CIi,,*m4?:l:q:,HOO*g=4_0tUpP0FaCMddR'=FA<Dpd%[g(!BVjuH^8E4>e9;olLi'af9*ifIJ83$;bgYnFZ+>*,nfJD+USlh[^?7>2oPK$!X^C)+N1*n_>=PHq@dSOk^=5h5^eh`l[Yi'aP^s#SNV;_kd5<XJmmW0h"o8t[XQq)RDGN^`",`$[KPEDm7F*nn=\PpP<XaFiEfq$=N^X9*C$al)"BuRM61EWYlc%8$.:?aLO_Y9G1dM5)r6=$Af;/S7O_IH</oj63Lq&+*j>FtGp8SfB\YV<LEK#'Q]?M%f%oV_@''F;?51_'hT,KsCuKj=V*Bd;Q`^;BFf'E"M"Rtlad)LKg+[[(ffk"boD_>JR,F'f(dFOUmf#b]OOO_'tq;l>K2>aCAK&p>\p9eZFtM+^[V1JY:FX^\2Nk7i4GPFkV14KFD)b0)U!`):Ei'OVHI&1=h1DoQW=;0gf<hJZ+,"0+"NamebAV:Uq8+:!"1Y>0(>KZ<p3V<UgX2&j=]jVut'3hQL:*S(cZstVa2rURFrX8G#ibuQkno.Ia8KOK6o`$L$FgRPM4jn=TqZkNKFV0t-0MYU0S;r(8(kd3g8]QN3R2f5d+Vl_%X2P3<'N:2M@R8P[l*."$M8i3k6ODd5urjC#ph:A)itMeQI]4]<ZOm[*tN'KRU(SY/FXE,T*[o`4Io,AS93UjS(0H@:lepOc'J!L;;G]$7&LVsiSt26#[ka#JJ2flS88O:TH6][KX;V[gi-m&m1ocfN[En%Rb9:9\U@G\#-oS^j[Vc!=9%&PdD78UN+GuS'>NDd"hj:#Yp.00`;On22M'e1#j(U^Ea9cs[IiK$fdf@K\`9>UE.aK.[IeX5TrJ!X7ekCDfRZ7g33SP[<D+fL<!m#TVf#D+nde.O]R<Y;]W0CTb<%(3^fWD1K1.&MVZG0G(j=MYW]?1=.FUObu/1aP53!#U9]R:F]4/JR/0"6:mj-jIB#hCXJ75^coDH!:]'bZ.Wot)_fX+[2#fKfgqKNmL/WD^e.M"NPOtMdirQ]SR6o2Ou$#ZE^p(qVdiWF?JY,8XbD"f5-@F2P/hm$l`HSmO=h((r2h**cEN"VA6Sh$'^JQhB:I:aZ_>a60]Z]u1G9@h,gGXj7O%hL_#]'Y;bVZTZ.i!H?9TNPR!]+e+8`kdH%!(r@SZ!)G7W-iscZ_`mNB+H-+rP,U2[;&Kr99&pXe@:N/Yu/1ga!7]Ed.$amSF-.Q[W+DA9'm3_dQT$[#:o:UbUP1JDAT#7CaZt/o,_Y40X)X'29dKouJb"C10+OB(+]'j;+d!m-6R%+*u-=b]j5P[76,TDS14^ss*==fo+uQ3V%'L<bPXl8U<D2=NfbWrn6oW*`B%%h+5[?fsLpX#9`>5Vt*B[oUNIo5uZ1UlV$.ZGs#:\ZQ!oiYo2caeYE4\[4i2UZ\GP4$+*a.W(33Pi3tL)B6FunGP:.e%W6G'4U]R43+_Ks)UC^Lnu8ug<[mIr0iW^CDh9k:o9#hnD2(8.M0N!OQZS!rbBFuh'Eco!r#V6E;$S"oD!-*DXlo%NZPeeRMA0:LWK+$][VadM_HVWYgQ3.p=+1;>2##j]iEb_=u9pb./_LmTPF<l7OSSG&l+T8J?;5J.j&&"-UbIMdo]'V_#CUW;lsZ1HGgPT1<q[*L>!rj,Q,:U7!0[4jn7]2]O9ZSln2iP5!R]Np;OiqRtp8H!ag>&Pl7qGsd8WO:jc/VZE6GDC()OsT4m"bdMhAMA0Z3\b>7V8IB<-AN"A,['$Pl:cNU(2u/NPcd*\%QKTeEgP(/c<.rp/Q1A83c1t2#bqe7i06684i9.Yn&'LPACohfDcJq1IO,'RB0+`fbgIH]V1@P!@L/Z\DWU8$AT+NBilL3KND%S4aufC-.6fbCoI$CW&27hO4tn$g_@kiF-\Eoh`aFUk8kc?Jr8G3j<[,b$-7ckeM9c?UZ;[-Gg]SG!\J]_8Xqn@eTt*rnBmFs](B*=^gr]?7M6P5I+GD`ckJnq,t"J*D^VbQH]l9/iE-uokd+/PHF0c#$aWVVd2!uSU+20U5>S=]h;]l!KNFG'qj6q_A9m@04[hMjc.%^+J@i2R!Pd;:A:Pj?Yf5d/Q[i4hV/hdd]_VZSan<sKSb1t??WAFd0i"1ZfJN,sAV%4<B9b$J@pZ]!dm*F@ZMpG<NAPVJrmU)ucF]S5,U7Idm+M<8&@A$;:M6"j9k(J`9hqqRo4.Jm^>5!d4^KmX`Ng?t+o[:mnJO9p<ZY#dpoV!fDZ8n?L[@QZ&5/;B=n$_6\R"2r@RnpW<7,kQ0dY]XMB'COLV*A0F<LC?njf^s8+U5-iB/I;uK`j9q$Hq&J\2=\t[!kX'h2It6][X3WXY9U[_UU:C"ioI*BGXtM_&V.gmi@Y@5#3<i"#RKjGuu]aqiuXdHj[B1Q>4&KM2P+W'h-#RA[=>6*OfE]X=4C2-3n".0],oo]XdGVQs\t&`?qI!NUc<`\@`kp3Hm0de.Va_NW5XWQ(>XbhZ[WFAJYq)ppSm#jt@/o.pY'P#V3B[XEp%(T=WHOkg/RqD]^pnn)AZK<EH`Z(-'TCFYf4r4't:o)F`&uFQZtE"Sl'ma5ksG/OH2ucr1i"O`,I/Vc/-(Bo(hRuEQ^9a8q,Lk'0c_1#`>qqjW)&-1XCi(H*W\@iU`agqC)bPr$)F;1C%.9fHjL;H5J95pT$8ninId!q*]'9)k#F;q4ZkH/)t?\!Tc&j+mh]L$$,>'70/#dlfuo:73"+^n"^Na(:5)mY;,%/sX\&`URu[piqTG_"Fi6*u`*t[*'5;\9TQ3^C0UQqBs8@Wlf_&aT!U:V>Jn,f>*K7+BpQW3;Xbr\%+1X@Z[3VjLB[3OS3g!()b!D*i:8@*a0^GNkpH)A@WL<cE1p'0kjO**;#BY);ZTCF?hpAW^>pYLsA892%g54"tp2=c(5P`2[`YI@lMcJb4`P-FgBmjbFMIVP:A?>CSh)Q1[)"^;5mu[n`q9Mm3@UmB&cmF9@tePa7t1%^aW:L`hH5Z=H`H/8-#:?3$eVRD+Q[Z^9mrC)!$E.^+?bs$fK"g6%__MB3dIL\2Ls:u7^Ih@D\7$q82T@-i9E,Xl6ta>O70ejKU#Q$GEt1FY9ENi<c.6Ca:M,Tb+gjrs>Z-,gd,D(T(]NT((WD@>6$oD@X<`Aq.5h;*<9l!Q]kQ/03+2C]'s;\Ufrd=Te]Q>:;%b&dFU1O*(FFD;;Y]aU347pL9=DZR.IQ1H\*ajuj=uj90%MUX?2Khi^s:ok,\(4W2>g%We2j/6$mke*9o3bq<9uDeXW3]BBepO54%:-=G%K:W*\D,(LPN$IPbYFq4:#t"$f@q0V!>BEacM1hh.BT!pcur=t28R4m_+lIG889#cKM=G$HE>&Sc@`cniUhmOY2)[T:Dd!5GmNB[PdKDeVR=g\Sr[W?rJe`:,Ops.o#HDc_W\`=f$GQ8'PB^Xhs!TFhP(an):=WX._To+N/2I3J35usHNi->ER4pf3aqp>9]2L3o]ara7&`ekG^_kYhloARY1eEN(nj<R!JL,S[]8[fgd#E?$'"go%u"o$e\!p8sN.ag[LgtZETgh7\IjKP04!E%0d8::r1^Pe;1+JS6\U4UM7A[RH6BFFO<0g9plbg$anBc:.oC)r$BB[KP[4pO9O86%cS4QDG6^4B!YhhK?h+J!maL*5(LR9s=ep!n[U])j/C+UPJ-'8A7jM19L%K!0Xp2^5GCUZeM*WT"uggLYU5[or>i<AN.6Z44)c([B*tXmH"7%pb^^!h;AqBLhehH&hG>WnM!?fTco9(=E`lA9/3),\O'#DaRVsroHuOZgaiL0Ph[7`DY2N9io5]FIsN?mj;(K]$c*7#C*,1BYO/rL<Il+=),]:W?#,TPJ+Jp]HJHdQ?Fi!\@PB.C3UI#pNX=HG7_Lgbsc.FNI48\Ni^!02.Hj,6:14[nn%<nk:;MMWl;n:d@&BPM6dU(0[d>7id`/5(37Eo@Cu=bR3U^ajql]l`gu1f+rsErrWhtflci!8<uVf&:\WrTMtiiF0`KqZSTrlr5Zet^Mu_+BXL..G3qDl^6k!]JV.V5rDrt]V/MK)%8[p#!ZulP8-Vd_d-bV:PtuKo,CL;db%P;O4bEAV6Rb;q0(>q]^eE][!XY^LQI4;T\`M?m6)bS"EjcS0>f')NrE^[3"$]?oIRg>q8Jn7AqJ%];s<P3&]UoRjm.m,q=AFp!.\!+a7kcg_(0CdLuNb5%4l.!5T+)M=ELb$72W:`^^$6#+:gteX1eDiWp.[1&DuP,%oGoPp5_FhMf\>QB=N3BS<g5#U<b$2U?[K9W%Ze[Zor<YhhpN-1s]uaXi5(Ng0DDE';C4JioLIu*Jh:'c\)n@^)0u@*LG^_FTX9]bDD)X15ul#[Rm=#$!"]m9q:A7jl%-&%eg8?9CZgr.-#*&`[DAcsp-"3<%:@F9l:9s.$&8nsgd;64"ApU(MlZo?m%rEi-He`S&a/N.(,GJ\r7IEZ4Fm8+fHm@@#],Tg;D5d(.I^9EORQB9O.7(-)33HjgHO7dR<L$qjA#8+p[roTK1>k2fD8,_ASpN.t\JP8j/JH2m8"o-guBOgcX!i9/75B2e!84\gFGt(!F("aPlA7dS3ZpeE[QR#$o:i89B_c&%fZ>N$3R@.=/Sg.$hjdP781.XE]*u1YA\e#i15/0]*^G!X0CqRAZhI'PcdlOJu`u;hf93#3u?;;MKW,!:_t*cdI>Jom]hLXVG?7Ei4c+UND'j-H>HpF2<LbuG@c<,n9_Je,2(k4_d"Obn>EQ"o^(gBZBBJqu>s40.2>%;\Jn_R.dQuIcb<<s3t#Ps\//2l:/TJXHeq1qlZY6D2^L1G[qDYAhm>WQGLf6HO^r$ARru[S1S]tu"BMt//mj\RWb"0M#QH`Kh^RqQt4G]Hm2Ol=ea3qKJf%A-p23hPqQ[h*4&pre^$"H^n6<p5WnR%h+n1s%g`O3m..6<FdQG]rl3H@:l";u%('`L]'!*Z@j@:qAn=#n2o&*6`f[nSj7Qso7kVuR]f/O%=o6R,W#7>R=`V"KS,2/>>dV6VTKRu.qo\3P@k*-h_N=W[M'4#`*]p(*BT.M`6AeQ08J(;I0HSXcLI]f:^s:[bh=p9o%UFWjY%SrRI!F;@N3K&de8)I-%-Ct/QB.:XA>a;WL(rK9F>B[@6;paVUNe(6*+j4(YqcCc3Rb`-FKbc7GV@fdDKnG<qHB<dTkc"BDLTk_H(=J.<rIiuhr#t?X+AXceHD37kg"ul$r>^o8q2]mJbgReEE0c7)hTO&dmH6&d%kTCfC+PG:^`C[q`feKjVjG4@"EBZXk]WE2%>9l]\$``Fq[e*1-Vo?UajuEMRB*5bOcHUt;&9rk[D"K>AF)Eu:Ql]#/,[rlt6uu3U]$A[5eVatt98qclrl@=fJ>%7TZ0iCK&9\cJ/5T9p"P0l@-ou9g;*U@?"0MKY6P"R\Mcl$4[4j'eo9b-.nYYMC'6AQF^.Ur7]WDcUZA2$kt`GUZLn#W8IB4_]5MrUFN!T](N7JMdl9fW$:-SOj5L%Up'G0;\F\[t^N,;n6C&N#B/TecXihR@L5>JO$.89sT07qg<\Fp?1P>UP-a*gW!3F[]":pd0;^?JtcV:>S8KW415V0hTiBAF)r#n$m*)=-F&o`_!bT)H!PgKrb]6^9A%lTh^LV"\U+BZK$Z(Ajm)UhnJfV2pPuBkD45_8YL#@HV9t^L:Dot2f?3<O<h7^h)+SfYY6-e/,K@:5Qp'%)\d;Vu;.p56gJSjG$@Hp?!hi\0mq9"d$+'"GVp#2SpmL8Kp.daK*kH\",hOU20A+Bb[F9A-Os)m3l+^%kcB"=(FKn76]4LM.ZT^&A$e[QZVEBRRih-3/l@Km2R'PXnp@:_6k/WPPX7J`97n%]b0;4m:W#rml]@E^n-AP0g6pZF$0LH,Ne5>,4!)=:2/50`HO[6+uh3Sp<aJp+tH(1mC4kq`#2a7>5?dI9ob1<GKaVA4B6Lap5^V2j`*$C42pe)W/63jShor/1,l*<c>C$DB[fQ!qd1N$0Hf-9[$*PbWPG/JSQ/9;kiOpR=?=<N.`K3,2ZXC0f/-b0dC5W-ZI6hW>'cjW=filkihPH/k_Reu]L)V-[qJ&ss*c"uc?>p_')c<UmaX>c>?fLNO1.QC\,o7$:WA25_HooWb8Nl>^%TUuO@Pqc*8&p];stru/_[J^[LpChf_aO"LGRX]A"su!:Cm\i*'SK,fX[0*q?O+qHCO1Xm'u),4S0Q4BfA^tX^Z33WVVq=>YiJJX/ViL29='pnM0r?!KL,g]pr/XT6Vs7Ac8_tjlJaVWe]g[A.?M>uTSs,5HHV.rLB09o8!8G8dPQ[h8[Xum0-`q_9[!o5IK)SGC;g$Klig#t$SY1/+X`YL*R`,&\M_qOKK!5Rj>37%iOcKk9$"rE0bRM/n(GY32b;UZL"1<>0N675O+$`oamR+;tcW=;8jC"_fiYF%A_F0csRPkj.n<mcoqMWm7mOGhUriJP5>:a$49C/+_n&5]#bsi6t"QB"U$a(3oN(+D,[,1j82I[e?WW-O:AWqO_XT:!1#SR/h`E[&[tHcKl)20#m.Al=P.F<@V,Hun:(M+RM;^?1c&bLcAK3a'R[i$EZB7Au])0@V4jH'#+mgbS?>)Uo:Y^BBT.Tu>q1[R66a@0ggXC?f,c#&0XB<)8?Re!']Q$2sC@%>hhF'SghKfj#\E@<U$B&TO%B=p_`Ks-\rOsjDJG7]`37$?2K>Q#rKu7&p,D=I@P`$6/X"C9sg735rRa4:q]#`hN&%?D3,6[pXY/4:CahCQku1%u<BZq2O<!;$0"Ef1qO>#,mt=E6qK4cTET(fp"j3NaC,btuel4[2Ah6\Z-0ir8Eg)$J*t@r:Fh9s;W2!eeT[geeqT.=U%t&8XnlUNUJj+/=&+Ghq8K'&BSGrFcjiJ7qV1qKPA;ec\,pCHc,!`:&_Eul?U=+YS,lBT.1Fn80g*EH(8jl6ZHb^J)[NKMLl1(+8IA0%%!b?3j"uZ?N_0WsFf`K@r<?K!VInbS6]L0XSI2JpJO7*jGj>$i2co9^NmS<fLnB!6dF2D<Zd#"4U-)tK&e&"P9ma%]It7D<?a8e(SV`FPj#/TZtJ$!t*i)d:h*HuPf*@B5\[Dt^Wafk8>jpp8IHJ@Hl(<Ol#Cd$9T2`fug:S49:,lEZ1'RldSbHd9DT?RkO!E@+upsnVOh%:Zf)VC8R]JjB4&!8=+&n`5])#Qjpf**'fjM!r&8'D"uMQk81RtJL7\F1)$9e`L%QKgWB<Xja&FAa4:de%6Q8GuP[C1VcM\!V*==glfmIk4_77Y5u5!k[Krknih?!:pl-EK[Wsj7&PlP'(Xo!kB_X];>UgtCQc#T,?:%Zfu?Hd(rJR.jQAEGK7ncDMVe_7K=@J'=:aXK$!H_8>\IpNMuG'5NHnNe"1pJP>"q$t-9<,W)p":qj[lG=4)SRJ5=C'*/3]%KCG-$^N*S,c%XY=t(:Mc']#0-,YJatIX!qnZ%D1$]JG&Fp7.Qfl'+p$-aj^re#MU1.e>tC!_(us@!`aL.e-_-LS3,TQ%aIXcL6fgk_c"f$Ok&H$ptoH#t'%e`Gi^;5^^1I;.3)5=\#/!0lb:`J(B>%p30b&'KJ>N+D=.DFL"`]AM:8`D9RTtCeJd[IO/2)J[[6dor'$CZppQooU>c#M;g`DW\Z"ur@T\1,F/F$OB+p2[HAMj'/jG<ZZfQ-s0W'_DD96U\RUrXTRkpXp'o[1AJOPiFEVP[f2F#89I!W=)YKVXVZJlXp%ii7k?(Z-L\:CRsr53$`Sqs5gjKg5>"nPtR^ltNqCeXjgOeeJ'3t8]C8nS<18u>;i>qq9o%Z9:]B[pS25fH[F;+l,gW*&Pl/U3f#/_A7"38-LDm>"Vtm'b9V<WErXU!gU'Y9,7np[6U8u*"J&DTG%.IN]WZib?P;WOPF5q0?6pHVP=,[FL_B=@o1W3qsKI39g)dCp<g2!m'(/>'Ct+Z+/E=+\]PNBE0>$m4[]+!]"o@9+,:3j'lc(l93HBYD8dF'M('XD"RNJ]seLc5DWc&6RCgg'FohGKNp#rO,/=>QhIO^a'MTh-/DZPAsSX@b5V:cu/o,n.N)V[//6s[8:WCR[-ZA*Hu_5e2D.,fq\!SB?YmjqOJqVqM6sE)1e80pAaq@;;n+H4S8qn);45`p,VCB*0Y$Gg"6S<HqNFc'>68h>1L"!nNtCFlBT#iKHj,ak82-hWV_e*h8l'Xjo*!RV%V&&-@R.'_YA0D/?M'?@[390#X;8=3tN[!BtsUAGs`/["'Yu*>&T*np>MbUK:i\O5qUlNQLDG,<3R(a^7Vd/%:&/2VNjE(KQtkm*6K1U".(#>[Oqb<_HBEV6rR'(*UJrDo7Gbt:Z*Jf3ZX]Eg.>O;O5WWL)ZN9nnXZ+=@f=S"_l?!@aNI9q#_R*#>6.f[<jtFZe#H5UJ0giK>!n]eB[i09rB[4(da:gl#/^l@6c2B^_^>Ne5&9l0f1FgT#B.T)br/!R=5Z'Plgq2e9OFZFp)!R((k1hZ;01;,(ZNtnU/s5t#3.eH^\D$):"K0]5SoJ>fCjtaS^RlN7PKBc\.3bVOUVnNbFS,4Ceg37&9NAKe#\?_mG]$SScS!YQ&iK/5OE:k9qmi*b4m+Q`EVI\p^g=Kmde1Pml[5K['qgpLWiZ(lMk<soNsr9Wj*t?Is:,a(#_?Zq9qJ8e"]OtQIU$gK[V)ce:FDI:4Z)21#00<.qNQ^TI5fP[c>)LCIHT!V,RKrH'K1b-o\f'M"HkB1VDG^$ESiDLPl/5jAKE-*7'7pB-a>Gi/I9`R+Hg$`VQbZI<V<T,Cg-E&X#gsQ#!cGJX]8TFcLCVh"Q0P=)>Xr[>eWm-B1t_bjkV\+f`)H0=1l4e.@<DD!4HoUiGVFPls1ec(Ja3GRqNZ(JOkrE8<J5n&MYNrHpL0no+u2b#i//aTLFLOR'dH]3Zq,iR7sgna?0kF>aYr5YKsOP"%S0#O6]c<<S1:^iIH=ng1PeHNUceN;,&)I:6"%a08e'JHeA=3r#cLbETo@"t`>(R?LA%Cm7drd/'Cnc1-e-[@r=C=m^ktTRNXtGd]"p3eN66<u<*3T#f;<b?D^TdPr/@*Mo2?/I<;:2i)]gE0rU+t]b;rc)k_H&>C@YU/(#YNO+hkU3`l+NJ%2F-P*d#FlRaM#3.le3R/SO&3VC(;HF`T%2%l-UIQ%B*4Cc<PqnU47T'8Df;MeZn:#U>/)FE#Udb]P=M%d>j=c*LJgpYEtF*E=>k4`@;\T]Vd%8+0e^3Ji)'RInGfY8N8R?K;P2+R7l5!Sa+/BV5/+)<_4O_;<0GD5)!Z\8W$@7eh/(PXNpQ'tV;aa_J7It5uZ#3duuS>6;C#)X!U1ZDPde`?X].ZuQ/suLsH;`+OoN94p4u[9nILl>^k\tB\GhrNCZ&B4A!N"6Ill!O%7+)^GU9o/?hasmD_9AY:DEQj*C]ZX6\h;D)<7)sG7?Dpbgb,St`>=PtX\0BMj"V]rQ?-9h%$q\a:C9Jde2cUc(:gUS+)F3`p7!SC3kfNS-hGX=[SOe'Mic>NZPboj'T`X(@K.]8/.XLQK%+fEGM,l*l-%b"$b8.Lp]Lm'RQ[U75;g*,uQ8uaM/^TN;13g=TV"(!j]_`W8A2oR\&EiDTX+EmW'Zss$N$D#E0op;uG]N4,9K#T!Z]Tmp'*<e;^O"L"m-YFDW:oeMXBOOB8J:&mC`9@*B"8ZRh!'WA0L`iOtCgI'GAjo-r+(qWpBKNPW`YM_u-G"fo32STcSUY.QmaXThS4V7N=Et8b0qC&?$t*/onU\O64.+X:O+QCo)2HEFBK872P$Y6S0:od5*MDal`c:+Rb1,VZ)ZrRP(nJK:sTG7j2Y4rdVRZaWh!FqKa.Ri>U)Ug`..Cf1u6%j"IYF-`$!Xn>O0?a4+K=!CB&NW,#bGJbKgOh6bq()p"(f-;@$6E>EIEOjt=':<..>7IJ-Qf3n5onGqVZ'Eb9gA[U>.;Y#tMR"@;Mb<]Yp1-$G8a[GD[Sb\ZrD?Th373M&9@m2L]GF3$U/2AG[I[><?Z[3q*,4cm'Zcg5>,e`J\@>q;d-W%",DCcRm4F%`04C@(4#ASG8RFZ^cBp^.#W*#%"NB>.KRFSQ]Z"4`+@S9i'*TCKk);[P]nqFk$m(;X%nh-o2aYW"d#<aO=p3&C?EcO'R]0MUbk2ES)qd;4s[2>260+%gMfPCVqqYh-iKpa&s\d>28`pL#Mqb5Iu#jOW(g.4qC'*]K%=V.YQ4@Eoj>pCpTaAMJKA>m2u%(b4.V5/.YkYf;DO+[orAmCB0I"<Ns+4JlsBhjl=\p/E5Cm##[+X0kq]^8$SEku-UmcuC\L?&F9"\FM`)6ku:6MHXjNDoA5QT1][_#2<J$!0.2QjPA`O':!a_/pea[eY5-BV)V`uK>8&n=Y=]8l&VdWE&Uh"Oat#c\';$d*oA7$S?PsQ9N9?(rEY5Rj6<Z0+e!H\?T^^Pe]4ZT2ZrUeI*u,Ca_fAmm'rEa5`!1.J[@iokhbWaF)?R2[^'j)=jB[(-![m"h7^=5='5$')hT2gZp`,V)TGq8J^q'b$EZE=+#OQ3l$7#K7*anrIhB\3s_.8[aaji^dD9Ml6DY8;TdR)NP'p]hlru=.YRJ"DOgpB'_>U-b-Mqe*8iGrEn(QUj%?mKn;bq]D&A9U0k:5CWWLE]n&cSmu'j-n20$YQ\g6C4^@,`mGUOl"IK;F[]&F=9Wa_;KR?)L$(#fLK&sS&)kR-0?fKg(;-@t:DL*biO/^OD5Pi35.sWAgV(!tdjKY%4`h_W8@$;/lA%c7[6M[rqjfGWMu1rp]M*I+f5C]0=]EZ_o`Vf9c$\FmY;6erNuhmV//b\QHO@(5)lGAdaS'cMDDk6DL61DYuH@e%;?&)LUtBsN4N:'e?1@@5*s\`u`uM2=3G!)K[m#5HYcunQ=LN;pUqGBX3s0-r=2n-TaP58D6o`Z6.;iIHKrX1c,i;k1:+i/P\F.\j:5acMlqU@Q^J[RB`)3T8Z\e2'n^o\4:u\_AA*.aX6aB7OUW]#6C4`>B`cB60J_i'7(D*sW)K/u1-Vq/:K)/9WZu%mt\.VU='[]MqB`GC-_VVQA-H"\-e.D<D.U])2YqaY^Cf/klYOBkD2D'Gunj+kUG7"dC!kHEK,QHtu%m]]FS\dtdl)Obs1R%'B5L0Bp^c9o4a`FJ9+D!Bc+Kh1t3@MLqF!@26F]7BAu/XJZ73%L<22I>F.S%^!T#g$c[ZqZ!9,>_s0k9ZZu)tW%G?DCd3621CG\uqo&2[6dfRh\_=(Wn:SD[NqWnu*+"DS[Z-iu(EtY+Z#3BV/@+GudW;ZN9:82un!as]Uou=KSa80ElQt)G2i_1Lk!JWZhQN_hbH#$S[fXR(gm=:Iu\%<k^uKg-aDPKcA:fC`fBmQ']7Oc\[`\hS6fj=e1D!]6&]W,]LKZ#hH+gb>gg0m8qarE,j.>hh\a&e<E^4*KGQi'ijP']>Uq6Z#u'Ke<nYK,RoO)'$"?*hq6O6rO;+]$+=f:IMO69SJg_hQ\h11/lHM3g9f8TlF>_\3Wk\Fk%GFk8VsMO3G]-H%DL"\Y8aPI6^N\)4#;SoGrW>:GGQWPrtHh*ldF<''8o$R)q1*+b]qXJC;s`fR;V];FuI9R]Wj52=i1Ho%<crb/>r$g8i-[A+O!kn4!)Vc7BZN(oXu?YF``?(?]L55Y3"L_RA2YS,7i)'-F:T_'p@q:<Vnf8h&OjZ+D,<?9]6-"T+*?Yc38nn2pt6TbE*K1m_"SD#6d"pV-JjR/-Cb<NE;!V1j#m1Q<l0`+R\XqidQ0eHI!U^jZhGcs[r$"^h^c2gp_Ndr65/"j'`nSnGjqk+7[$sM"*Z`!1S8OA`FYl6E$kjahKd'NjC?UBuMcJc#T;]6U\<U!7,GW0GE.CU).<H^]JcT.tH<sDI+U'UqRKZh+CSV9W0Spt0Fm;5/oK<AU(;iipB0nS^T0WYU)3^/#":P&K+]5ASC%Z#4/0t6JM[1_<Q3e]cO(L5WIcmrQr?4](iWd^A7ECa,o_<Ke"uMB@Z&mo#7L%oRs39N#B0kHl/j_-:L\G.8sZ3_)2Da?;24=L:bm:@5B5_fGip>U!sQQ+F9iAAc5dpR;q=QP;!_oDHZV1cUcM9OP(9tJ43RUk73-ZKuU`?s<I>*(L5&>=B^_`,+$I&4gq#84mr0Yci[er2oHWS*A-7F]FZZ%8cJ1pJn8B@9<k9&4V$W>3EYRss'UdV^g-7^b<M@2kZSk?:QEBnp=6h1V+<t,:hY$B1M1UkEPU3c.L?eLgS(S<D:"!o`5l`Cn_,;O/0I17Mr1t$FolnaeZMnfB7am_ru6"2>Fg/S3#%C%N`"JQHDhXU-%/+(oD:P[^'deg5pJS%J^HHD=NA`gM+kDSJIpkUUpnAd:e^HiH\B_+Ia^LtoOo`,;3m>F[(+)eZ%:K6'nHAb)ZF``n0jh*stS<Qr_#>"?O;\Ef/kld0GhCsOL\"bMO=%rD$jWEP@5.(%C0Z/s"?A"FH#]I`gt-mDN#;.Q`(KA0A%pl4]*At&LAtdG.bl/5KH>m*%9Gs-D]mf!r4Eg7GU-o'qd>ifPT+@.q>\/,GS6Shcpk`N1_!6g]\Acn)W]=t$YjS;T&WZ=H/E,C$:o^*f$IO-9J=G/dqg(2j+TiSIH?o`g5r$m^_f-hfH&Qju.$r5&nI#?E.:GKQmAgRjm\Ha]`-1B)YhI["ute8bFkX#$3dBhT=?2.'Wgjq\)PI3;W;6iWLC++)B<%1lX$YXBc9IOD4\F'4Va+h`9"%TXgpbt[r>pV82s-n@R=CbZ%seaho&p7%2$ofX>D(^Ct*-Uf'g2!aKj\;i00=36L.le3A[BJ,uAi6-#rnDjYPm_<X_[_(A=$&&\n80%9=J1Js/7$PGaRCQD>4/LNp@N/]BG<fQUpf#ZM@S[\)'C\N^Au/'*8`g(8%a*Fun/,k;VAe:t)rg7Yh95,kX>2.TI^FpTc>E(MZ^(>k),Xcg6$^#h(e(Zd1[Wn$`Pp^VPs;l5I*q#qr+UDWJ*_oW[joC!A\'s,m\%6f5D0It-]3l.n9!lh:bF;>0M>%[43Uk*S?=Sgk(8dmc<qmm#2mj4si,T:Q28-a;_I,+<_(;WG5[@>iiQ&2hFi/\!tG(Gil2!_;]QMbaFX+7O_W^9f_W\[p\s3,M9!8Ot3kEg>\4^oR<^C>&E422CY18\3a_4n"?BZh;XStcE!aQ:cP9ID/1VagCenm:U\:q]\EV1heT=H=SBJGj*`1$u,i#d)j3eXid*0H8A!35f8GjmnAPnn=+N%M1]">4$OdU'MkHWmdrN`5(o<&gX2h.eUEXV_5n[Z>D3Z:+]JAPR_<2gd79EcN"+I[A1K,T.f6%2Yb,N:G"?).oX\H>NLcCliFIVb8hBtp]`(R'UMrp6573jQYKqI.D/,03]rWd2SQ!eJ]hiALE:B?I(h14_[+bsMc(_U[uTr\2CSHYf.q?6Zeb)Qf5$"c`1cH7hNC,YOCa&?K6%qLV;Bs:g+N&i<r2ahn/LM762%(kaadK&C4Sg"L'!WF&Q,q:QT#COE8dDuHD6bVNj7_`[*;^sW+Or]JE[hDJLh\C-tGO+M6Q<$04BofF)E8$KgEui7lVf;kaU`NZiQdj%MfT/5;b+R\0>pCd5ZO+d_+[QgGj]G5!Y>A,S`B?`e?Xa$T5imF__jnVB(RQ<168#BUhDpUUg+>*%-HCSt:g;BRKW`5R[+.,">nE1Z]tNl_n7o5cKdATmTFLUmC2XsHWH%7a$T@P5^-8!rf,J;XpseOR2BM-7LB="-@!T=]I7G;Jil1=RZ<&B:[q0gA3W.]2\XF@k"0"=V&?&>LubpJVeN@UD8HrRU9D1/W:Z&[PC,%k)kj/flRn9sgUuU+o*f:K?s[*U\GrVN7roLrEQ,K62f=@k.9HV_Pc5P3S8&r.g0\e9fWf.;$n0KF-3b^AKn0ugW"keH[cHckgfnglHC&E;/G3+$Zig3V&**-U3o\Q)m^Jg<6FC]]ODM&iVMRrU>J!>*`64\e[q1#Gd9.ZRVg:Y\CH>'_JeoEZuI='G7XrK)cteS`c'sb@#PauH-B6/rSjBd&(3i07oV8,f(Bdo&U!n`ep18%0oLjXn:aelZA;^Ta-R^.OQU<tXcZ!K\3]0-<]WGrSsHQ=^]feT4!;O(`\IRtdRlH8l!NtMm&i['3f:Q*V`)##,=;kc7-K+B/@4AK-7)IDuk)Vs(]pF?a9LgE3OH>lF:?sQgC/+2Z+&VtcWqL6=\>JeF-;b9^cNY2qk&3&d$Ge"_,7-.3<?saIFOQ!c'I)'Lq^Mb*g?U?B&u8.RmC%2=]Y*A_4lcsp55TKWf3WG:p2Nd0*o_t#=Le@]BOaS]TCR"5R]gT&<\oh63@t[EPYZq_6-Vj]`bS8,ClENSDdLu&>+SWk5/2L+YR-VLs/Kftb"2mtXuP="6q>)<JfX\H@MYtUO^&T1959U;.@_7PN*0rI>4j)/p7m<QO3[*Am;!]kU"h<mXU[Z(sLiq197*>J9_Pi5'Rk2[co8"uI=`)lE8tj"%5uZI=P+P97]GBLLYBl4]1m!AIG(Kjob"ZRqLeE54o?4)?<.$8Q<MlrbS8H_)jYpK7GQE,TXhW:nc=N"A>_A+Xac%n:9eTVE3uMXZu)aXc>T!f1e+=DDbdQTPk9iu-(WpVifoujr`@gNU1i!t2?#8@[3Wij@Y8$&=MMs)j!Ldeb9@"HgMk.\"-O1='BIBBLt3YBA.%j\2%#"GF$8)Q"Y?Ia^*.&h%,EtKX,9pq'F6SFcPp`$Ntg321=YRjL4S!W/^e:S7G-"-W5Cs>>+bl<u*W0bB[q?CiYumt6gn7PBI+VN+1B>1cjsScp`uG!'d+47ke(LV2%4/D6c#r,qrVOnCRo*bMlC=4)qb,^'P"G=+OSO!6BPJ.nF6Y,UED]nCsRNR6.N4-6#B/W02=3<E34q"aJcD9K9:TK@>%p0&_A)I-tLn1]u#K'/5kf8kUN$3&SnNTrlB/T+XUqM*]K'PUjE+SCI,XCgiJZ13-,qD%Wl0UlY<:`Eb2lq37L4DFXDgGY8\$$a`Vkh985*';H#Mfo;g.ji=rSUM;?Tdl_Tdud,0o3RKG'[CW$QS\i"q:gX3&O8@4OgJbImiXk:UL[D>]$,bhr:e6>?rb8$:L=m!<AL(K((&U-+!J5lC[.NBGUFtl%@31M?T3?M(ND<`L<a[HHT[o':B-j)_q6m!-&?"d-LPLa2r$ic+7P'L'qpTFGX&18_U$>6(8M)nc"kuoGNF-,"$.k9?C!%<'Od`*$(TQ2X7n+"0.T9W\W*@(`)=E.:SsG4Pl-\C^7?h(t_>SYn4%KeSXpmA%D(AcK"C=3ON3H%;.1s"Qa@>NX(>2iP_A#_dP5>09"euAB$2CL(02.S\396rq9'olF%(2O/*)!7g(#7bsIA>+GKO6hFt#.U#=$8*:A2QPUo6U35m`$./)fmg^N^1[q5oPc!4*7B:.Xolb(Z=6,*sZiX.AUK`=3:C4lP+a`SA]cO@QIMbj=eamugrD(2`3LR+I=d]1QnS_ChVR1&[X'Y=plnHoaD"cB`k6&&4uhLOb5RZ!rGuk<11hr/Fa-JtSNqfbn0>!NWES95"c(4Vm3DXC(6<mk^asVjU*1<&8'f#0Xnm\HBYn]TBG^&RC"8$pRNGon0^S/4'bMB.g>=f.Q"_jc+?"k$0O]6Mdc9=1<-4G1ac[066#(=t6b>IpAQZ;ph1NXLA)a1mSTWEaB4O1\[-OP$KZr7+sa<GTg2LP'HsE@"A[96Ea8GO2X$#ejVqD:;k["[\t@/)NaiegE]9IfeHDG#/-=R"jA+?'=gK;3,^>W&r#$$R-)cnii`9M,A7?Q,3?e#uFQF)e+9$7=oQi.W<h5/R3'[D8GD;=s8_<OmLKK$:ml?\LWM&F'^R06U^,./VXBPA<>3I)5DHh5]N-)$eFemO>#X:^G>4*Z*-QDAD+X)]F<l>'Q\O*2!1$2?0IGMlQ3sF?.oFmWQKgHn;R5A4NMo8gS38bD(i:?)-OmjKXqJIN?c[Zm*:WI'@EtAVV/T1Sc<I-u@F_aZQ>VEa'eN#_>MFP.6C=W5uW)gK@1m%QQ&?1^r;#f'ZH'OZan^dfjo*XOedgg79=G^Y`2mE<1eJda9tc3WrAmj`hX3^+`ct:ti_kuqo1oI9:B6RX6DbZZeF\VNdO-2k9ATSd;B(nKt\.'%+:Y^o5\T1u5LX%C)%J_T;%cXLVAV'hUQbml"-^7Ic`%8G8r>DR-cYs$3<j"]1&3-KDh9]a23KZ7EgL_mYc.LW6D;@Ij7'U!j(6oJQ1R.^9OcSr+]IPu;-"8bRF,8q5QoRa!)>Qb&bL3M:o)Idbi6-bP6UCYKib\=Ks0[bYGItcre.2,#hq%:JEl'd@SQpsCp&8")9dOHXI)]JQhT`\\RD6"%'"M2s%BpsmMbE;=XH=4=nK=%q#OGY:K%d3a&QNM(d+?gU7=aL[VER,X/E03Qo`plo=J;3o%#RH+=GGdLR8(-jO%P6)%7gnOh*.,g3"$\l#!"dD#6r;2Eg1YH:>C^':YGk$%3"_(o:nV;0J<;dCkLe&`1:44Q!MjommV:e6aP/Uc`gl5t3F&B5S'$e;_;8JXe5.M1#B=.)c5]2qdOgI_nfd**>o&%\L_u?VrS&&h.b,+#Ejpqu&s!N-!9Cn:e=DuQ?WWM,NNL!rIaSAlVA56_Q/`+(;Y8>e_*0S08agFr!A._84p$c7p9?5_sG;>bZb7SPt&1:To)]+>r8I[n@rb85e!T[.H<`>[YVUrf-Kcns(lM^qr_[t\QH]>AuGf;W>.<.ZB$$@0`F4R!E@"`BJ:BB5D^@Ld$A:6T9`>ZIhOr5$K)X7SKpH`/_dRE0>qZG@8'NIKPuYh6J"@W@Wr6\\$ihE3^RL\"l!*c,LTEa2W=C<+U+.fG*^k+bg/97N*8hu8,<[-cbJUZnA7,'+mdf+bZCAg`"U:gRr8t52O:rYRDL8X*YR?4g!?)t/4uo5`"T)iVloU(>c8WXMaqS_oPrCK,79c6iT9$>1+IFuS`00&qnh]6"gq\B`V5($c,._=`6/1>BN<buUrXsX1?^TU)A6&JrHrN3L1'o2iE.Fu'Z&pRFd79FZZ,erg!A4VIQ>uAFpf$'@lA4l3DjTRt/LCRS]llq,s\rnWR`/GK]-[AKuS7&>2f&Wj9N=.Og+Q2&co@1UEWB7Ot3OYFj&<a]ZT6UTOhdNonbX"47_fQDrQ*QgG?FX^RYJ>@.kiuS)EBr$V/-JD\!4VGIr`?8SKoJ7;[Bq`\4OEG.D.6B%=[4V5h?g24`%JJG4/0ciH8V\<tcu;*+I];":BL#KpPn9m(G!`37aW*r:n5I)47EQV;d\7iam<N5Nlqc*Nl3%\Yp<N*(']Eqsi#G_;&TSQ?oB-r^g6=PRTSK?,7M/bEV!!nsofpp'M+<l%'AmT)4q"^:W]:&:fu=Oi_ZGCK]-1(1mghq`nCX:tpMEC'FH(&/QtR35JPaqbAnRZHut+*.\M2OCrO[mZ5r;7I[!!]WRRMP]1P!HkA34T;nSM/sI%em<7T4=CdC&/<R#ZG6=l`G:I?+_5Ul<$,TPLlF0X%Me9V=-7.3^rp$'N(`Ud0E5@k2;jcadS+DT_msL]D6P[,&P>9CDd!l,Hee4*\gbkh3jH3Hrt75[(#A1ZpVAW]tNB>C-TchpXYoX9V\odGUba0s7Q3E*,.46)`Orhk,YnYRNEQfJla\P2An&7h,i[]\T)YP4(#DjX',;QK'b<MO+DBU`E#IUJa,6>W#JBb3iJWC_5\ep.i[CAlNbsq,CXC'["B6Z<SL;"_ar@==;PA]$9[a;JtRDRrMakN+OP->m/MY.oMQ-f?g\p=$oNYBDAtm\MM_]_`9bj'cFa)dSX;28#SC@oGF;u(t3N.g%Sk9)7\8;I,j<6G&)G8$5SKDQ4Qao!k-)L1d0=A:qZA.ZP'.=G-n;UkP+`N0^'@thbNFGNN6guoZ3bMSU$#(LBlLV7.;OHS%:NrD_.pfkb"BBPbb.bB;>*!a)!@_52b"&$^c(oAX<_e5X0r#Qb$3'(<p-U#Ji`:O%@1ptN%HUn1h7r<NJb#s#o2t)9g6iiqfGc>\S@J_V%T]1ZF^Y"9!o3pZ9W;/YS4u41WJZS,QuKpudW@!gplZ6X`%r=:lt4eS[qen\Q-1;7p+P-HAFp)1)=R+o_ZRO+huAIqQ5a[P(;F;X-_un,ahHG=\#s$2=pFdI6XK7O_Z$aTR00b`]-f:bAKW-p<^]X<qg;.>,93<rncg5k#i7`NXZ$N;2F'UeFL/k>bj(2ongQ]$LqoSl=J'\6H!*h57%N9L.F7RZ(Y7+6[9DK3.TMo#;7KEnr@e@F)%6u-9o1<=uMDVoO[(5Yj3FpA_F]H`Qe"].)77B=mYbeSnBaaUD.,jX.h@QkIQ^)8@+W%0ZM@(2Qdm8JX&3BJf=[-CloAn\t**`&+`:&!ME44n]0F\H1Z::98kr'h/=a,DX]&mL:KRbYqoaW$c*aB2js&tL7TKe>*8,'3LC,P]:fSJqi"+[6`1&)1X?Y?)Vt<Zi+L).@M4e3paflaMBUQ-m7@\[g^J&r9N;KI?+a?#ft"^Y7]6]B;VNj-Ljh"l3TfTg5N.r/8:-ChimJ6VKICP9TJKae!><,`s=Mq;URNhuE$d&2*(j^dc!9WFs5L(?E&!FST<"6-oetJ8<2[^/9ICa'?EO,MbPY86,F/-Nm*5m4K00Aop,O[`)Z;g9I(PjMum4R_rjl3kDN='\QW+2C79DU'aC5]LODq%c3DqLe\m9^ak;_9cGnai""ed=a"OO*]R"$Go7;F/Y%:9<"^nri0@3E$@C%#*"LUW.`_9*Uo_06F>pj)P6&11/\$RI?`VmMp&-)paJ.lE`HDdqc<AQr"&[G`TgspbX\=j#I&!,,PTSrhbl698))rnF?':N=p7t"nhZsN4:1E]*\tS=sdXi,I=?O$'q'kC=GQn7*u6MqY=3\8>,Hc#QI$1Z@P$=CcLV%CrkDQck_hCHlOI;-4L7oB:`mfKRd;+s%Z'YlV:i?VH[GMXN6lcK"aUU),6o6:Wl`r^,(HO<hB0GtmloT0pq0ag+f#d*8*TDP.W_8bWEJ[E3dqepkN1`QPgI2)B$aS`+LMk=*5F6SOWIB&0J!'Mo;ZMp5_E[/GA/Ss`a,R]+TZ);Yj7VIU@!gO*<f,p/Xo+;sc8='C1G+B4*OpI5OuQpIE5>ED$qID;]r=W6%!tOU5*RmL^6]50#Bdo!&m`F:_YP0t4/jk-g;iDEP[nqWe%r'rrA_Z.R,/]L98)q-+%op]\R'Us3U^K,(aL2\nn28E7;%.Jck`=CS"eF"nAUA+tg7J3mPXApkTK:\BS41o?rf2IntSl5i*?Lh:0O;LdAfHS)WoL-fqV+:R^J"uTFI/iD:aGP#!j(.$`&I!_`i3>_>)Lr0Y:Kk=8JoR(f=5^mgdianiYANDnjI]XR,^H*O\1Y?sRr/lU=\Y1dUpIqGf9NCS">$(krJn7Zl<EH[OQcsch0k3+9b#rg"ri=B7f"H4c7Ut3W=P<=)<pHPLItim%)B$eQNU\=Yc<=VH^2o\NL027`bRE"Y#615LN7sH+M#g:TKEM;pK5oHLoVTl5A!OKP)<00$Pjfh;Z@4O"j[]%'.-,8Vr@*+JK[f<L8Uk/XL9^".+4""YC`!#Q]^d4)MR/WG<]#cLJE[)k_dMsbteMfnS@$Z8G7t[Kl.k1&G,("VAhdN:[!oB$E"eoCI^a+NK!K_pGI[D;u)U,*j%d3ljDN&J)/q]2oM%1?S(@Nc,&+jBo'NR0:8GtQrWU;Bu@#j]>8R%o>VirU+o$at=$6d"^QTi:hBBE:FZsuS@codt%9WTSiJEdn/;pC3_K[f'*5q]Y_hcfR5^l!HaGQ`d(_UFs"MQbGI8H!KrF@4H:(X:&EY+p]3t.p=T%OSm;A9/?Zf5H-XdCQeK2K,:\YJli=;O]q[#m5^W0O$eD(9*g$<0k5JBntE)Z3+'BHD?Ghqo15e$<Vtti$=ka:1jBKNHfPK@ngBD:WYJfMM"NZamT4ihcp^G9EgaEBN\9')]-3F9Z1E:o4=nNK.2uBrh^B>#nV?.LTV7utDB'ZoILu(.N>l@-cMB-KuO\</@#?FFK8h[*Xes3&324#2_D2KoPlnB**S_I[2)qaqqL;/VlHa5cl_V1';65jl,X&U*rM+f^0Pn*MB76rT#EiF,X/?io[bDhs$S_R\<H"SN)?!aoOT2Xe>W7g?lg.*`GUVg@BG/0#W^-$.p:PB@r5o::YAoD)>MW`#A2'!>'[pZnX:NMt#S=[5=$E]Y^_3LDoq^%Z+g@.fS]$tf#\OU"uZe[9!uZ:;Sju'fr%'$![]K3]GcK/O=e+f;YW&$D_T%Pot>a<+m63=B#T^</?ZZ([7FRe(OTb5PYfuItfYI!j[hZeGNa*AckTZT_OJ18>ALB.W>7A(<=Cb;PU&b,*5V"Ehc>,n(B"V*<$8EEK4cc7?V4e3p+\INkj)\p,))eDD2br@_sKDk`.HDt<jf&c1G27jRVYiFX-e9jdSAqE_NaC,4>mJI2`B2lcp:be>t@"TV@S\PDtu*n@cXd[a"QR^_7D1X<Rjn22+$'S_,3oLWQu\r?omApLmD/[j:m\T@T5P[Vn29!Y2DT-Fbq1V40&q6T#@K"kW=8HX(/2Ae]0ZhTX;HEHhnLW"4"Xq6!HFuohk(`d"b*9Z<ejWJWiX.ZOMfPo^+5I=Bb07S>Wp5RILL%!>R@C5of^Wd,&OS6u^e+21@EiJ>hG4Slm$jT$;`0n2V$!C^d=!'8X<m?T83TKC%l)tZh93iq,_^Oq(>=cFNdU\+(J1S`mH+$8I],W!Gt][(T^CH_2qi%T9^Ui/[022cua!E?aQ8.R!>*M6Uf>pPn%<+"$Es0X'`Q6(I.Hbu("fnQ=Smacp<8Kbn+JM5OQ__&M#<m(D<h,QJp4=9+_.u7$TgVf4ATmPL2UCF77t+Fi(X(q"/W/OhDlHXO4u@`B^1K_*0mO`70f?Eud]*"*?OpmP08@WFraoO$OsT?:s8YjB"Rsm*bc$dK%=4Q`ES4-?sf`RV:rNkhB2]m0MU5f>'"(kFVK'i4lOV7"OX)TH!N1SAd[smbd)j1)mH<+Z<1a"D0`/R#6Mf][+SA268j.YNcW?>Wd(?!6.U3"Y>:'[@#VuBr$KD..[E(r13,et2-i,@l\h*7=3O`BEK-@e-Z-Du`4brrTh0FpGamV!RD)co[8ogrEHUU2tEj5W'J!%m0QO]e)Fem%ZEPd*KPh_1S4-UPl\`!YE&.?Lh-A<0cVf8ob\g5-a>SoqDgPAM6A,DuKA,?CPYB0N9!mno\(LsR(a0iX//PMS?)2uOWd[-[+iltGG+(_O'-6LL55#iHc,qm@\boIA[7HsPCbS/f;*MRWWfL%gc,$.I1pk^'8]clsnQu">DRq_9mc$?)]KRU<BE"^f#(8#`:t23tZC#\X5fne\TAthNJ8+.=j?u;t"@h+:)`[Cao[gA^5%m@Z1B.P-M]ce$DIQeXOG'6Vl\ClRQXJVHYf`?SSd_CdBB]g%eJ$DIEE*UWHKuao[l[1]@f&&Z=<TBfTKIXVl;Dkd'f^1Gk,AXr"a0nd=$HJ:/(B5=\SOG.MJkq24.57sT#q`uGido\;4t@<[:IFV=2lFP.:>3'])[H!-9J<Pta^aL6pp4>$sbpYN3OmK.o$G&pOBE(On-`Nl^%?-ZpRlVu83\_OBWoHIZBi=G#cs$!:d8pB.=$GWZaOo0W4D\?rqP!a?LUp9oi+q,!>p<Ge'a.d(,lACjpoMF&lkBqe'6Dp.,6X*tm.\b+;!@#jS:A'X'\BnGLf)6$XZ]%g4[d+1p;2PXLXhj$0NJ2;c0YLAE56b(H\UgSPrYZmdU[L<*>iJP:M*eZ<:5Z7S_VoSLaL7)'E=,/&(b0m"N7c.6S20_I1KidCh9KN8h'Kl@)XCVM)A-O``NgUq&]@/2iLWS#B$u[AoRn+(KT]VWZjM0>Li%u/B?$3&-Mluo=&H351,2a,.Ak<nSc2;)(UKUJEfHKKtch?]ups(JSL%6GISsAL"W*BZC^c-VX:]?'.l9"<XnKtS?K6;O<O>W3%X-='92EggObD&>S!s1Ik?4+Rc.nqLrJnV3Q9kg;#Nn9Q'm?h$`58DS^]&]m;bD@c.mm/:k8"E"j!;04:e<a+&X!^k1:V[_o,S`7N#c_DG8JrqUS->r'm0*Z?uc386V^P[@]`?&t8scD-`2V0kSpF;(n57N0q?n#$%olK'e^@7Je3Uhjnp6a8kLq+Y_R3sfIMhJbu_TK_'.BJn$qX[,u#\;Al(tpF>d<7j;je)\\ECFNVEc_c2$8c60,nA9_pRSu+bD4E!Gt6L,@,87SJ[*g`O]9;[c9oS%4En?fG)!5S[%S-tD>(8e9f8qiAYEF3l2<;,oXkc;Y>ba`1XAQ?L6^L;_mL?0M*40=FZkiV%tRC,SriMCPs%D&s$c@KP9"Ek:9Is:Q;SPia,::T<B:E4`oH'#(+7^A`WaS?76L)r-%CJnf7[T`T"rA1*_ql)"u+459>foMXs(?jp>P7W#sGqj?c+[un7#sE21!!'ic#p/ZdIa4[],MG7&lkdc*(Q#/m(cS\ERgMlMjB]f%,p%.72!Xm9T..?j]kg\-@=knM9jEmn&7>4b:05qmdG:_UO!"KL*fL+e:U]5jB&.T62T&).:E$XjO.*pKVkoJ"B&"F8pXbYT%ER0G38Ip'ms':`6`QV9GE]h:ucr4J%qSIo5#28:Po"SGBfVH3*4$4/7R@5q^0M%Ogaj2rZ\;YaelsifLC[9lXl)eoPuuG?d`S-ES:#eTM_Z,>M-+GdceCanMbF'CQ+EU)b%r9GB2FeoG-H(Pq'ScXkgm8XI&5OHjCSuFjO>l7Nk#Vg3g=WmPu(YI0dCk`hhTmI1N3GZ=XuG&;W\aG5)#G0H'di3f1Kj"aQA'0c8uQa&Ep\1iHK0j[T<P@F"$[#%fi!OAHM)$$?E&sPr*uVg2>feSHY4s$>Du^O@ft127u];p2`6,BR;]mo+7JX4j+6,HbXY;,Q_;81U+Y0Q#O%K7+o[RuRoZ09_7GDT$4DOiG'Ecj:U-"*MBI,!C?Y'aNSDANT.6H!?uHV(:GtZ'J<8:(bpo>F3d2A`;-bK'(5CHrPfNmDpdH:jG_RcAK.qW>b2-cJ?_)Y><Cjj`?JY\1*SIOF)t6`HY"H_s8)Ff6YT90K2TP1cB/N1gbhX7m-XDKDPCrXFca)7c(b7l'u5f)8+%uJq8=6>(`VW_*1m\u)"n%O\V(T8Zh9Va3VX)Z8>)TCW8:1.DnnbsSfeOPeVMP"dLuZ9<&`&f0$!\Q9U%P/D-'JcP*TP6;F.8._O-cL\:cgAla2m!n!BhH=qakO:2&,?`SR1X5`r_`CFna/L7g0*Ud__iL6iqUX+lI*6/LJV4/pk17tmjM70/(46iQQWKVu5jbTP[Z),[VbG?*==m=BAG]gA*u&!SQ/jC1#%9rs.-`o_\ORc2pYG7tLp*;ChK5PmPh(a/(F01(`[6U;,Y.8SSMA*(I!nS^;$]+KTS3tj2FqA\e(EtfCV^?\.;J"aW/hM28Q#Qm(h[7oiG^5\!EKeUZW\EuRO7Bq7WlOJRBNeGE[V4TO3UOg,."aZ]"kXH0;TU%Mj,B(?tiI-qt.o;n<ceUo!!S@D<b$]2"@j9Q29%^oI6q3CTM>CIu[@?hDhc'#SJ,8SbWl@>/Oq<6)U?0F4I[H,&\%,tHmYqWeBsi&;!!$))Q?l;fqA`op=u/q#Fl"Q#_7c0>gEgLfgq:_t(ZC8j:&fW8//#e_IE3aQ4)G'+aGr)r@'chCd]snm*_XAbtmL9MP.K5"k,Vc$1GPHfhP4Q4T*Rehm,q.rM%boRM_^ANXdce?fT$t1nR7UF;%1-\m,ecp>qf*8K!%oVtji?_F4or:XYRl7M^1_LMhtoV7@FZE6BY%'P5B'$.aWE^!Ru^b=s(rA4**B,<eE;sZ]q*_65@]OW6(\pJ<"N!,HJ>7$1A*n2!+E#W\6XYQNHCV&dU.t$)';,LEhU0C[8Ai,nGqdde>Wa:[-nPA-=ZnN]CfY]ra5h<iQi1&;Qg4+j"h'QO(cr6`+VOTT.a%NN@kq#a5hW+;d?eB?.iPR6PAaq'F+Spg;ruTarK-HA!jn5ejBXF!@)*J'Wll#=!d"Jr@^dSl'Akfla;qGBU0W`%eM.:N1nl7+(l"u-;^B1dbJrR*s@Fh2S)5'j?nH/d6tbe$PQW"HLGDq8<pOBE@n+j6R.MMk3hsL%hq>hF%M6CP?=6aqagb4g<H&Q^g>649g2klt,LI%4JO!af0DB!RT:EHY7YB6E,J``_k%+A;'^ZHYACcN2_*C&Ga(\$7/R:@kfK1KrBoQ^ZX5ZF0`&*e[d!gtBi^@K(ZZ;-oo*l]p.#0`e'>iS3aqHBAVVZJ#\s;[Jg]]k*31&1W:-MrDpRZtCb^.oU/<n2`-AM(HR*/p1O2J=sR$E5#QF3$m8>aqnb#1Sa4h:gOuoEbOc^5g"u`o<(tW%leLUm_pAH>I_D+Q$@,1?H'NI@9>;mh49e-"+1(LlIaZOJXmFn,M!mbZ=jh$%SDKq.Dr@GPB$^XUgb#)XG.ri<VK+q^"SQD!&'4j2Hf0WhMlr\O"R(B3bY<)BgUJ=Z2A5:0tj9.pJbV#>Z[nLnJg/>W3W8=p49;?'[b$j(abXbD48u:pbuLCUi^@hK]VGp!BlN8aq40_[XuV"F/>I3]$jAE///Vj@Xs@6>j.O#n\TdP4p`j29[JUEp)QPl&]#<n3&8jO0#C*L#25&g3QOS(W#iZZ9kaAQB8`+pWO>+&[!&Po5sLQOm+W.i5-hpaC!UkGl5"IUWDp%MI6m\3`AaLG.b$drd\m]o?OS17p_Zq(KXeDRd;2`*Q5LtQkRDYWBrq]Y-KK(pR9>pCor/H+3nF=Thk/1*DmkRYaa\R0"VL;:1c:EUVCI>Gh[>_p90h*+9i>'F;!_^R-G*muZK\ddE2'`<_/n\uqt7QfBn^Pc$%G2;&L#F#,nV+DY(!!@quJ*.H#d6@$d>qg;KJ\i-Fe@(@Xl"F^LEOLp5=3]T1Q*3X\E1I/AbH@`QEFU&M<e""(_U7Z*ac.K/RXa<pslne(p\?8=<dapRsaA`i'U)/gI$<ilO;UORR#"dCm[7k7(*.>ub'ulZj!AMd9NDe7j?1E:\Hh;eVZ?^n^HQg9+H!O/#9@k7dpJZN`XX0'@_D5%1Y`'2#K6J)8n@UHaJ`.2L4sb^,g$Qa'-rYc_e(WL/_ZC+!5/_LmT*VP<E\AdJb6`2.#!GQ-M[6PuK:V]iB8+pT#2qDSuMMRD8ZsJ4QkWACIW]a-;M8JOJI6'r,6bae2)tFN!gG^7#q&n'8,jW7]Hs>LoY!VtJlK.P-51/e8\i,,Zi,,V`^4[>d?;g=Kp"rHIP4Q,YoMg3u6URKQfmgut[Dc!jU]'1>=9-V2EJBskp_.Q5K?;U+dj=X#L6_<p'u++WlINcO=F0gSqq/l_j?iK$A1Kkg?kbunL-SD!*%W-$umW#KXbnS+Bcb^-XN)%*W3b%&Wg)#hDj%*HBRP?="WrD#S(c&8u<&N.#5ok!lRQ=Zeu;sO^U-0H+"ROjE/K2"]clq+!%HJRYhC's5.hN$l+AJ`G%'hn_B0*j>.7@0DO&G]iqIEa^"ubR<VNN2?D.Ja?ee[AbVtL=prn6\9cB>X,\0lNp9H+soht@$k3sY&`B'H(/6@du2XPP#2"m*#paoZIU.Co:_<NU`1fiIa(#74V`":a_\NWs'#<#^DZeG=9puNheft4)&16Z-kkr52?Xm3S]2"E\:f)Kb;8+d2V)bqlL]+1,H+,dh2jOp9q@igAYeHedc=CT3gEB,j(i%b,e6G`Pi*Hn?#T4Ep_mtq(E3HO-OH%nZ?&g<`QC(;'HEf$n$IH$@p$JMTCu(0=_4V^9crS:pF`T9,@jk/8<(gZ_g_jp;]<jE&W-V1X#e?(Hddq*h?et=]obSIY\NG`$$@G\oDKYbjA'K+/kGT.N;Uum\^kPRrnPQXbSj1>Bc7t1o0=>,!'"P1]28_+piZiUZYY+!:c#XE4+Cf1#F2rD/dJ%%U^r#g?+72T!j-q=G'Sg&PIq<oMl,Kkn"4m%'=)]isUGZ_q6\u>_U3`$-Qu1_<#]Qq,qr<.V/7Vflr@#q]!q3dpP9J8j!FijmN'7WYCU/^Z2snCq\Y$MglD%eMo:$JhfjuRnp.]':dCh)a+bU!IjA>)ra.0pWo$79<D+a#h(&FXPPZ-eD#(a`"DgA;sfIn/hLFcq=!rb%aOZ\E\i(/Hl1ZRM.mAKE4_H@c\+3NDINa^,7.@pCADD?*"GM/5Hr%a54XicpBNHi2k;1I`Kd,*gSjJjj5=f3hs.MbdeDlN-\($"fUJ@RXf8^@cC.F7'$Tpl5_%]CK$\(k='M`l)Y#"-5H2\8i7eMAEXEAbDF_1cD0t;(&h9Llcc6`7TYf%7nctN,b''<G\,`U4]Kai6;_`E8Am]+S,-57YpV+A``2rV4FONJHn[^t&;U?gSV_d#mr#->>t*c9l#T;+#a?Q&(;o@H5arSHdU9_+Wo_jGItdXh\pXuUmbGLE$:FcB(uma%s/2U-8X%=IY=e&B(U00*q\YI()DZYhKKJ!P4CK:cl<ime,6[L"[]PcLS*miW22r(+;q02[q6KuTM5S>q;%X`he!Ys=6;hU":ZKfsO>MD4F<2>sYtB@0q%1Z5<rM7W?-h4E$s&YpPk`A$qBWEU<TMF$Ip]ZtunmB=NSa_kUC;/j+FFousb,l2;!*-m,8h8f:MrF)hMQ5s3Ia@\`3bm]S#@N7e9>L;bl#+]K1YNkJip*;u3[CtI:s4op`\BnurHYT=5RA&%!VS*U4PMM:8^!l2Ph/>71fZ\hgunD9S0fq+\]o)$KAOIULRub4ra^>Fkh<[/mlPMXRF*d4bD9tGN>B"fhe,C6RRAs0gUO/!BL[XFVEp]CI,"1h@g2J@EkhX&CqNYIOS79@/2_u&#J!Y@;APG&U,eSBSnUUs/`4!_FFQZ4lsOVKj]9Zoa<8V=lI"5j5$BO&fq<iFub*bYqBEtaBMI0CK(J$MhsU4Uf!;W`$(,2fT(iZ!.6QV42Nbe"\.o=H;nB/bsQ0H/&D$EK*A7N/70M%3T,_=T!8L0j&5#)*pl*p1jZ=#j)/tXU)W'?3Lu&[hOEJYij*P"pU5KY4^pM07%Lu(!5Plo;FEB6Y@K8)]hl5^>:.tIYrDDM0:pblsX?I^mW;+6Id7aXMmlJjaooo9c^Lg;%CDioO9<^+Qcq4/nFs_b<(8uPf9BOd)Fa]1VFCG*l1],P9P-.)Cj-B4+%Y&2giMC5&3H?8H5p=*gCrsLTHuq9.iSQjC*/RGjas*`-T4j-?8;tMTE%L@g[?rDkobPR!m*U.aVQ@%btq_u[[6t;CE&.dg9m4ZWQ&b7q]ODQhmOKLGkC9L7*Ch@0-h-ZBmPlC+N:F1:PU2$YLh?^t/R#aD&SmC"<+!RlVJAl4h#`=m)WVu;u^9`,N;u?5D*8uIHCe@TH=dF5Fmg?m#od'_T\4u4*G!UW+XZr<CKg/_p8R4Ne:G>&34nY5Sl\!F-F&.EiS@/r)2pUGET^mZ&0r.7ib5/!rZY2a%X*Y"Ke0UJi1$?dI/AKPbOP%WotV\9H@;IEi8KG77e&@\tgt9AL-;Xrlca:UXF6mJ4<&3fUh^Epk)kMjk;5Ep0XZlQ\Q.jTQPe&Pl8lFO@.+\gB*5,*PLGY:nj%+=5BDOiM"5Z,4#?GN1[tL=+ULJ?_ELe-c>$kK(o04^.HO,hhXiFoeq8M<J&^"_eA']?>O;4MEWkcQ!".]U$l9tD"A(1>=-b/C.Jo;*$Yr_$T"'1e%h(B'6+qF8(Jma6fQ]4bd&6Q$W53i@1gl3T.f^h9lOAqHqXrm=(,M4bO#X070X3d'[dQ&EG+TR[A8JNuj:'q^(YVOBhEF^E;>DYJ;"bu3Xtj/pH0Jn;,PbBul,!!uLM)/_D>V[h"b2-aL38sd0_XiWkU%[\mJIhfe$_8^%19edBL.:e@Y:W[u8bS8RM:>pCThjn3(#CU@32^dDp/mWW*M^'$2T2A8Q9;-rKGVG]%s]STaTq&S=.7.K_g]9Q`GaQ%[j/\^4jp+e*6]:h.\4^FiAi8QfEX8At`mp1f:"5B`UQ2(_%P+jK09BNIIINMce^Z8<;EM/be4M#?i"R[p^sR&l(gVp8<*+[[bh3$["T!o.E)eEAJ`5M%KT2RO`(G_M7jIB*9jle`\'X=c\F#Ge`dCX=t+Y@%)Q>g+4da."9ZWFj0r4")+R9c.lB%Qm:hs2V7A46U=6Dn5sR'o>,S'^K+t"_D!&_+M4=s"#W.P/fur[/G!.!7+hhi>(tk6"P'*,]]%,\d0=9C`FF%1N<-]m[\&L&or/K^UE[!tp&8iSVjZcH)6@*03$>"fE)&..!4,O[=(XhK2-3+Q<R>`@uME?+\a_95;5RPW"/F0^bl%\Wi8FiK;]TD,ePo/dN%]Mc\o2`8&#/L%T]j+1\)*Bn;UMUN\CJ$E+'4UID+gsLQ6oB0R'6I@p)t&[Da5'q(Rg\&(@IDRT1V-/or=,3#g(p,;0.FQTh[^:OcuBYHFqMDPX*rj_;_;8)#((VK!oLEIis"Ytgl.aE\e1/%%u%p(F;07DX^K0T_$uU%L5i?XRILFBBp3JTtms_:2s>bJYN0Mm53S5F?ssIq^VQaSt-NqM;2A$&iuU#L!n5r:sU7XeXh.A483!KbMLo83fa^G-``N$'f_nsC[.ue=1nF%JHt$/V<pMD*)d6=&><@_e80.:J?lmFnU\CQo_i[HcE)D1tt%3-!5BHe4A*(j%^Z#F%?i?4BnqaD,fMt6Eg/[it/r5?:.E;itpZ9*%RGaNEiOD#(]8oq`d;E*$7$(..S]Yoc$#JBG@VcfXX@:$2#X`/)4mdc1qUd[Dnr^n@3>/9V@J5\f8rlSsJJ%[qeUDH2Q!YJBa)F4bj@Y^RbpK94AK&NOGOlCJ'%_i]XuOBPB45*:K%3a63SJ*mEh4r4cA`a'-kZ"AIm.cK"Si?VD@DmHZVL_2e4gB%Zf)m],=d_nKufM3IWZ,jTqBGn3'3&5Mkr:b'+h-#kqDu#(>PRl[\6#Ma,-iFTX_5B@.jV.+\g5]F<X%%&NjVeGL&%F?,;e4=ZHmT\.]qM)'&IKKe=2#<TsV,g&p\A!oNW;t1FnqVc+FMJ1Utbegk`)VFo:aUFE+apU)1S[8-n/M.>r#(uF*;6'pPN$W4<-EBCD3>=A"&S:CtPfQ]4XahqTar[4e*"s#pnODY!#k]DiWLZm)GUMps=J.Ub@GTD;.OrK_0`EP[2*!PQC#;7)"h[!JJ6!0e)"kC&cW0)BM."T^\&Ha1=Dg;KK0ZYS&8]U)VOsJ*&hIjt&OlC/dK*pW<=-/V28s)<`Gb:gfm]*"dE3M1(to%mMGpIH<PrZid!S61#)j9d^G6'$@Na>3#@!=QF1s#eTJB!T,5YRf1dWG\Z0In@*,%.sed2nU+4\b)\Fn7XcKGk!;75Bc@Y.N+t:>b_l2rpJ`^APaK-bO78@]t0T%+erH$bM4^M$!Wgpr(,Q;=:b(NQ7WLjOO*p#+epQ8WbEfhl59(JfMC'Le/%>'Vc1F=p!6:(fshHUjgD&do0:pI>k09E3c*+3`BPL7V`''on"oob;9>)dH>s+N"3q"#*LBgL9"0=[[ktf,98X@L"nU4A"h44uZ3u.`ecT.tct@Z5*P.#CO",G3EQR8G$Cr>EH)HFN5b;e&UgfcZID>_OcHe%ufc:'lK(i4Dt_uU5R8#=;>^lg74p2%DW\pE8ur8P7H.1MjWurlD,f_,@_n-\&t.j2,S]*=8A+j>JV"tQdf1j8,*?iQ?YGI&'a@)Uthc.h0i-O.T;I(R4M%=;t:"<f[7cHt:`uuV)cb2G<7k-d(@be$_d6'+#`riQ6$F5;Zm&M!#:m[E#,Q)Zs[7eE/eEY'kpAg,/>,a\tV[MaQrIjIJHaG3hn9\tcd<(QeMmA%cR=8kL^ZF=kAsN$<b%f9&\]LHl6@.,VHAjIK!M[)gb/+n+>0nHjZ-jO>>s%jj_dM]Gi69r'm:.E.`\K`j"'?j%07TUT%fO@YANS6LXboDQ6/9brJrQmSJ,6:L$QRN_SDs\X6q:-uQFOR2!'ZlNYEUae-8u]CQI9$6qRtNY)+hF?NT:6gMS@`4!>P31C:C"[)iHsXRi0-_2jJUJoMb@`bm0e:gV_t/smLL`6*7cgSW:hi"Y%DOIOYSF;bID;R8BBJr.'06q]Fp_"_u+*a(?Uu`J\p&7HkL7]@UFPTk[1Tc#eQf=qgj_r$Ett/eEJ=4)()oS^spL2HO`(L^SV:30.m,E:i4G_@4Wq]Tt,l>>?\-X2'(T!SPJ-*WQBBKeRj89Ed8;JVWb##S/!CEaD+e`6K[k\[9fmo(]9U7`k'ML]]uZjVF+s!WmMpa&Rg)QGlZN1<S`cKf"bqp1S\+OJl\[GMP(B!oA[oZ?jkm2(:@B-,5.aCV/EgZero3iNO*,M\X,$VJEgca$eeum1KR<KX\\E-hHKS_h5rlkeSpDl@JbX:Kuf&V&t5Def<'ct4<8!8mE05CX\;U[6!ad-uOcqM-q17M(?W"D,_fO!.^6Ze6=^W>!l+'S9#^3dUX_'GePBVT^R+H?fj$iJq8BpZ&8BcN*-;tU.V;MR'^33N[\A&JqTjc+&30\5JJ5*:kRoi6JZ)-7&k8f"u\OO-V;%B:tVeU0Sk;rAs#16QYSboV(uiNV>=qu/:`QIfs<CObaqH/`q).2t/3Sd(P?Ip/$E"ZJY@,A@G^J?CkhX>LmYEP;CDKrNs*@#<:V1Bf_t^MNH([iFar2YBfJnu3H[LHGUjRm=gib3ie2$Ktoa"<J!og6]p3,n=R5NNpmce9r_si]2++%22?e!Y%>J0+#m->OX/^9#]PDO$F%B_uj_M_KO7T5Abls9YeHe&FnIV+^hKRiMb"dJ/Q;')ur]gI@j'8>D>$6k0o_dp"H1^.M+6B60dq6NXT8.LR$n4+T:`&X?u^MFE</W.V:^`LpV]-+>B.OSU&p7+bI*JlZ1E26#sqe@po#7tR8o#/(LIp:4W(#MM/ULgkXUoke-<G_N(h2UZ4W1jE;'IMpFQUC0g+^Z>H0[mE51\OGR.Z/p<t>D+2+PD'9tg8A,,LSZ@-K")0f:jMQZ,@1;7K6dVd\D__OB(V2>F#(o9/(\qL*A\OEg43lHh*-sgIL3dDu@_HD'kU#Y(]$p<#\ipe;40JdC6FMFD/1Nj/7'q!q2+>"H>TKK.RTgq`oot[5c:m0&pfI6,7!Mg*%2?H2"6fE7H3"U$(.k5*H<$3&B?/G.5ML>IF_#-6ldD7^HV<1B(Xm_r%(mP+Q.I1%hi;CK_sAZZuN4K$*&kV(!#!4_:p2V6j4WBmaA.(iC],,*"kCFXN?@_,RP?PD\,#`tj%fAD;)QP`0^_j?=^3bUr4I;KcLW(`TrZX8,GlT9#]1FK*#Cg10Oq3!QTeQi^5`J=\J0sb#JGt.PRL&+MKA6fA.]K=NLG8u:f*g5Rrq9l6oI]3r#qJOC[']S;/Y!^"JZ"eT,>b8Ub%s7VghEOVGDMd(5"CYRom3:C_h,^\L&g_fm1p"LpIo`p;(>n3FYF-o_]:7!+p'IM+<K'8H1NZ"0"!uLiUV;kr8%ITb$#^'IH-&#u+LG+/('<ReqCA%D&6$Zd*L`D1ZHV4!YsR%MF2$em`D(W[QoTGEr$1KDgEh,=n\Xo"^*TAf@8R64JZ'nEds)9^f/hI'WORH^cGqX?c3O3X`NN!8!#!q2o0t0C>Cb+pV:S<1<ZS;f^Gs>,SmF71_XRrFX&YtU01(3t\E4#F`CV%+(jg.+Q6.$Yb3Gr<K+a$$X(/R&a<j[fKIE.\9Q3#G96ngm!s9C-G,Uq"Iu0<aF#6'9%]3V8_KY;T^+V#JV`G`$A&2ObZ2uN263#:l+*e<-`7obh(,Kirp0\bRm(QOJjIfhCJ_gBuF?Tctb!/+=94/;*=H"IMF%lk,.B9Apl$>sM2',0VY4fu<On'>0>Nk6,'P`@YbV===_7P5e1+4k_TQd:G]q_H5N?^%r!s].p@e0\&Xkf^D\%QZRH+fS3W+k#j@0%uWK)*j6dB]@!SP4*<.4;=2RM8F%+GB7`,mb"]Ij8D7`mhPO*n]dPAF;+n,1S=AX/u.uWl70c[$%Hd]@m-&=o#TT'kE@ktD9oJr^#Ud(5P&&o['i.oGM'?IT1%<j?H,Vc?c\"-5I&maEs>1ic:2Wqg+:;(]s)QLMf;l1IXRooO-$o)d!]Fik=+AJW55o`lsXLi[6#bn%Q5i22F)16D7D'IBu][\piDPFg?*5@$NB>6o[9/m]Z(+TE,COF2jn9`_*]lD?6ZU"ft]cqB2-G2JUm:LKD;F'XOM!hB=Q:G&`%0)Ai-Dr&DOZW=gkVjZeSt/2[gSGhA),A1pJ_&%g8j"]$&NpL+'JVaH^\0#VWa4:f*n7&GmlD")KsrQhQN6)slGE!#[dS]#S*rN%aYFp7:]R>WJF3X!nd6QR@CYGJahI&06bXYj(*@fDB56iL$j*C6,UQ6Ki7mTJ9jeE-d_3WIpO,gck]XL@E?mD\))"+V"mOWbt7@J:)qA0S=s9jG(b`<\-n`':@\"U#Enms%6AsP^-Cq4CSS'#@'D&>A6EO.-MHK[pit1-%_Lcnl\(LpnnIS,W]Ac%[m?JdV%9k43"#\-#lRO^s3nuE!a26DYEWR*rPQ3DdgEhA`lu-\G:*a,Z[<\l7m>O/&Sd%"l[3AjtlBhK*hH^<Q_-h=]CgTuX%IFRGl:n>oKV(mhmReG^cXO]a6a>ZsB`_2[u'#p!lgnjA>k.+ordHp`H9Q!oZoj0@VQ5'PU(*hK6sr+/p(6);XsRopA,l!nCYgblmG3\i/d.ZUM>%6-<DL8sbla2k$c&K%'=jd=drb3:Z1fu+5^Naf,Zhsa%.`<o.9D"A[]YT*uuJ._oq1o<j`/a\r-t*0:I"Bdclr-o71-5+HO2?`JO%j4W'1H5e,c"Ijg4:KL3CfOm<<m:!-:Y6,5f6"N%I0OMEM5^\c30u.C`_6(-(PH*XmER2Tqg0rAn#FPh%:!QQ(G,D>fU_D/ho!TN+<@<oE$%*&b&m:@r"Z*p4s0uMY"=\DTG8fJ*lhb?lV1"b#rf1__8(2`XX<9SI(ub+Cr_,rT/d7_%W6A)U>?mrr`5.gD+QuusUPp<U/B3MQ;5#GQO=D`G=&dFs/A3:cOL3A2pXc.R-sHYW'.VhD%[+SfBdMJf3H@_-Z2u*e;LilKi+^+.crPq:$>C&J?ebJ@p_jic,_V#MN[e6`(<Q$[;_[#k^k`JMghPUI+4Bo%i?0&>-8B`m@RLgQ(9GF,dHf\hDMkLN[*am2iV=SrU?*l=\&EGV78i1kqle-jf=1+>+NJum",KlhR]=d=S3W#Xu!VHb43\e?#1^^dD'![uBu".I1'r>GcF6NCP"6]@cnAEJq2SIr3j=A9_:;WCA)Fi)V:jB/KQkXAV1-DUM0J&HFg#(Hrrfd/"o)m_l!^MATfO=F\MS)WM+LgXh*^`(00RAEA@`G?*(TY87W(Xo44$7e0=KZoc8#W9]E$\V3;+NuM(ZH'nc'%_-I)KCr?S[J2H*f$NW$?Q:/e2Cl%J**$E-IC$7#Rr*T_!,)`qL0MplY#@m'9'Iu'0lI)qZfSq^"G0p%%%qFn2rP4[dIF&BWTa%(U4pg96ii,\;3_UGp^SiZI'QaDbr1)<W*KB)V'&QN1W.!9(faQP;a(gJQ_2Hl:!kQ.;JD``Ar<)h^f?'fNJ%/t_2jXSl>[mn/mq&6S576qkBX6Sk6k>NtAppT-;A(e$0]tuo-hb64)LTOsG.snJ64.gc$jLil(bQ8YEDo&S?%XZoj0fBt[Yc@_[+&,I;[Le"U'p2N]8fiWu_T&lI]R#&\4*NgTG!<?!TUhHj4')IoJb"gsX*'Ea8pKHR!AA@X<qa&3%4SlOgt2nFc%5FH+7@=*qnER+:6,_rQ?o*/H_qT>^1>+lV5f<-&111UE0EBLj!Hr4uk(au1%Jq>*C-r8FtEu'[Guj;bu^Mh(Y!6%I?faPcc8au$gUF.p4'?n\'Xi.@ZDRfZ,FV2NgjR>@ObG/lDqqVA=^'Zl#M3Mm<;TVYG`ngsoA#=V/"$Rhl]QW$*;NdEC`57`;3]QSApkrH`@>A$NuQ?tgo8R/B8ZD<I%M9Q_b+MOZ=<Zs]u]cqUoOf1=K0LM\Uf5F_*dnIH%,J;]Qk'"NPc3k_b:C*P)qlbF&'eb@UR8m#"C^Vq+`H@@j$Ago_596^$#f[%elh$GnFO"sVgk:mU^l\:C8SYl3.(I$:`Y0+9dtmW7u:k=d3AL$(-osNfR^^4kIQ0uq%,"/;?p0]#K,ENF_ePQ;h^JU:=k-+puaIhQ09MICt+S%umB2c"D%H#nsK2H'm.<M>'_Y!nsCLuNb&mV=2cF]J<<c`d;ueY05".DTW_G'2D-:<[KEhj!'I(%oiJ#TdUf7kRt5@Socd)YD**WqB2u+pgg3NAqHAUU:Ll"*HB19PZDeI)M"=m@g.lpn7O@>Bme(Bm+1k(83%(pAEferMouCRKCasZ,#0p^C8?,`X,TL)H;l9Omd"h@=+)'p3N7\$L7m)Z^dFf@Ae*M`@pj>,GnG\s3pdR5q#fQ(0G1Ms-<\>0&e0+Lf><;t((E?c?-C,p1bG=<"A11S^\9)ofl\5]&$&9f2u7E88c^Bd=l@BCkB.nRd0mDAo/<,sV@CF]tNfDcRC*st=p7o6WGSp/]c"hk/4mtZ[e9hi.@edZ%%$s(g8h7UdZC058L:D8;B(X!dA1HKG^N1'3aLd3YTVB^8]Tp62APEKeQdt21<!=SsQtt@bA[&`XrWQ$g@Y:)SJF@Plka9@JK[ARj'nf+A77k]7Of20=cbgcHGJmm'LI?"/(/IGW:j<8brd[;ZSPUgQh_B148+8QjFcH,:;Tp-7.EIa$(9ftoSJQF"F.sI+a?a-bCWHha4ip(32U<>fX/=,[$*24doPuS6(H7'(RX<IX\5NR/MbI=ke%:((3ZK.#6Lr!ss.WHXoL$g]a&g*._.f;/>DQGF*<J0&7iFUOIliX)Sl/)gN;8$b88Wgh1>$PH;P.An3D]8)Ooj\9LaNm1Qj6dg.>#8?aK+=Eb7DddCSgTFis6iC!VO/X[:.FrU&-DZArirtaa`.&kX,)<:?KeD!/rB9I#).'^E"qX.;$S;^WS/RoA!Lk)Kr"E,%iZ3=,%UHA?<O^3U[=jfqWf[:6RVamDL[U=';lj8T-0?.$qg\5N@_2QIU*;P_cGOnoY7kq2kNf5DH#Q(Wsf?D0b3h'6)r-R`p%(pIF:A'$2m5F'4^b^AP0ke4o0:nk7VgZ<-L4VH9D_6.&V;Qqm>MBO>^(m_SuU^c\:*ZFRp-$^C]i#FeA@R=s`]:H$#R)"qcW-irN"pNN)RUHKn]'e=M2*M!+lC$J'/@04/u`#44Y^:30rqN!ga$8c9]^^Z&_P0hES_sFp;6m!3-AGg9hUUcL\2^I?9`pRo(]*3aB_!)6CmP6AQsl\HB<Jc5upq^_=::fq5Hh2L`oV@n?,)jU4%q#DPGO9#]U(inK6QAHJr2Y(G#_RT#V"IH`LIdRT!-hg,NdD8Wbp<1TpA8mqQ]Q:4S%;(GQPTWIuQF]!Oi6+JbcTo@5&3#9*RE+0u7#ga$(l,!udHqDRD7Ps_&uQ`2+]*-TT=97VAeUIp%OfUVLH-D-Y%ao$(Dd;EUi,)#78SF"2"^7n0$(Vq#JKq5MNphW:9]ff/s$(J]mWU>l4VQ_;uAgC<4pl8bZOUHH&Cntl8lE3dHAkp2Jr\7WS'MtC9Z%!;M\Jk?ZV0',`GU5!M^*Sj/5"u4_-U,&iT4;"#/6F,-oS<&BFd2^=N]&#rRjVaq8:]?u8=Ag+t5fqK"<KeT;B9_!3VoU!6\Ir#M?_3FnPC:rfuEnO;RgC7nTBTST9U"q?^;h*T(%mVd-tb!>SH`15M]70=/W(!nH3R35f^aK?I,#A+:HWo3Oj.2%V.l3,<^[7*TEO>4T7\PMSfaCufrU#o31N&E\HRa:uBA"L4j<d8M3_#qPat`PVmN"(AW<Ij+kX'gE;GJKncdh;S0A]k!D'HI$Z&`q;F!p4t'*V2i]>l@**XhArtAWA-A@n52)H)Z<u\kVUQJpihtT)4^P\Q]usn7b2t/h;+C>uQ^`d4Wb8YaN!n(/s_E'[h4I(_bpPM@dd1p*C;TJ/r@O']O-$<4j]E7A\4*Vl\$UGQGpqF(4%WA10Q<%lH=P7,b9dPLVMC?(<s5tTNc/._r<#8t@s#r)]<WAO.'i1dEr@o.&Y]*CQ@M7*CieWAbJl+_7&R":hK^JK8[9/HhLPo9]W3$.S3K*^ZW+WgPQ4_R]\nA3NaFc!H8T]tV5-^[XSCf&,XKc]a*c/;=&.P%I"n`223SE;%YN&m'6R#>jKjVh`W5Z"Ca!P4RYWth='\C&[jl#+6pJGWNDo#IDE$+(W2W>[!\kXk]44,(aTROPcieGPt4l^Dns)FU'E03]ua)@Zc`p+_M?M9M(6o9FSdut\8j8`%*-CXUnac2-a\_6/Icln4n*>SCG9!l(1>>(6E#&e_1rq8"];Pg2j,_o8!>1K"cTF&J8N^0/S'NAmUPb=POShg<j%%$pmf,@(DX]]K":Zh0fsjOLe5KI\fnGtFU4/'UO4WnC;!eG%9JdPF5&3niO5qo#iK/PF2Np;2])<4[#9ip,OVTScl?al\eO!IMZ(<K_gSdE7+F1C<q='r=?f^>p"5h$$:dhTA-_F./QplJ')CJ>QOC`(l(GlB&mLM>Df.T8^_B1+qlrUQ6CT-koon=l(S@abIK:$@fX.\F+G]t5Ki6A4r_HN=Vq/uIA)-B,&Q_Ga3^dk8Wc$M*@eB3k&OJed'!I7WpldsPdHNn3%ZTq&t8^1>B)DJH-6'k\m_T"._P^$l*-h7#Fm14K!6F3`mrb[>fWMe3TeBZ81KElq]L]^iacA)"nSr/71A1V#,c-um,bO,qLmMmSnn+ds0H$)Q'/!Bc@\hPon94g'8B@EOe:DlEIXL"BYg(JAHJE2"H'DkR.4V3adEP7A0p3N/q#`KN69QbDIPDXf`5&KPFP=R99dmLiYoS'[I@!q./i'9)S0<7Po\g'NFjVK`\`R_;+nHelBX8np[5"/bdX%Ke+AM]$B7SRg==P/=d?_eg=7oq0eGG#KW()0;^kf`pFc]ML#Z>OBoN/#K.[FC3=DqSbXa.$4el0d=j'8-MV8ZE(j.29fS;4eE,e%2Qu@g+=X^HEUNi['ZHaKk'XaI9&5*lH>Y&PrqC[[d5hgSjrua'XBBT#&'"p\(;t,`Ss\.Z[4!-c(m>&H@@Z/9&"&P%ef<>o-&ip%"dXjWUgq8m(J*1MpWnW3,hsOGkFt[lo`(S522@s?(q,cF4u5To$%TPL&%Kc0L>OJ4P!`A:"E.44.$dl?LlBm4,C'\$W<5]&a(;iQWUX#W:oq<k`*Qs?^kYu)!(Dhn&Am7SXJ^3s7g-TZZFV?!)K'Cq&/f;N-T5Y^tAS9GV=X1&6Y8Qo;rk^6O*sPn>2u'a8-gNneDu;cFJD#m*aXT60+U$U@.sDNSc!c%MiJob2te<%II;rQ+&*Ju*XQ&o>2$bGpCgQ]Cb>^,"XBR#IOZONcUqp[tSYm!;uL2%!G_n<LG"7u\!c5If)%*/fM)9%AAH%>8Nhief3$!4I/Hqbib.EICe=0KaNe[qhH_52pgF)-oNs+>^G::G!!CZpp&/)FTe%[VlpK7aEJ_3uBOJ=E^SiEVaa);>1C<Qgf1uE_O8L\_a@nS8XGM?p[G\feI)MDG\("^+f`"lE5"u;\)V$\*nP<.r)O#h!o&0go395Z^G@nnVId$[*k1KB@2MrGRSB2g7G0nX(8h_=g1A[HSDFj@\nrHjWpbZ5"PImu(L=Bebf>IcMD,1naTef2PV`h3d4P(KpN]df2U51rbpWdmn`PQ#oT$nQ[d8B:7'j(1tg>b\"0V_tb2?ch\r3N"+BrBCZb9,r5D18.h'>QkTS#mi5$ASsGOtjTCE])2sX`Tmq90W*3I"i[>Z&?K(=/8]O\1kAeiV8pE*>*]d1`n\9\YG9YO6k(EGCQ_A@$Yd@ETp9EChn]m;F2GW,3pqX/^rgVD.<psqFM_Goj!E->i)-`g,7hQq;kf.,MJ<X:b&VOt&T9-PL5Q;cpD4tTTu&&X=s!r9IY?EhFS8]u?K#&HELneeS'(A<jBCN:T&j#M>W[qKNkSA9UD>3l9P,Z9\9bY>[IeQ7-7JrFn-KTW%IQkPAioojY%t[9i8+%)]'RfRjPVGtfShC5D>&h(rD/\\HYa<PXK)2>?%GKDH)_sc.@3(tKq0u>^9o_@WJ#'Lac#B0WRSN"XN0u!Q`eIidJ:7@l=bu(+fjO3gD3;\AR?1u`;@R!nui+%oZG_Vg`5m($&]&D!`W?r4p4^(bWGdq63.hF2sgJkT%^Q+q$/UP%oc-323W>kB)Y^;5trZV;I7lR4;N\Ab$Ye<#u[SL[q,\@(ie;ftH$q=Csl7)[gD,I*:$<\WUZf5!c"UeH(_[JVKq[6q!f`+)&Nj^btbJ]gdtu0BR?_URMF*;rG\kr^K.YX%2\62;*\K/I;?8<C&dkDd;^bg<XKaA>;dOD9+b&VWLnE"l!n+REc;FeSd3V'\I\>W.\6Z6Lf3Bc<YQ/f880q.ef-\pV3G<9L*goWhoZ[r)H<03FP?gS$impC1KU-c-rFYPI+=aQC-M=V"b,jIYKU)7Sd*'GH%7?Drb<+0D3+4$2[%Tmr*CU.]C^%5-++W^oJV5HdN&1(E1/<:$a`75c6%KlNd&;<Jh>eU&ENq@g3#fka)#ANcObY$H$i9+jAe,m72&VD]>2NDjdM/,&nE-T#Z@gW]5'[lGP+Rnek>?Ij+m(P/grE]As.nH$6Bf//5%i2(uC,2Ii/M7.:UJ'uX4h_JGsAu7'&h&H_DJnhH_?b_F^UB836/<'R-c/g]pu"](?QFcX0ML(>447fb0(_3<fgOe`T8VG"du6Oa=(6;1(?(,K>_tGD,RZ2M3k:_MDmF85K[ceQs\N9&H`dI=/4X0^Pb]].?"/-<,([1X=5pe/.0hQ[_`UDqRgNO5`=pb>.:,U9X>!Ge4,&>?i\*3h(6C_U&1XOUPlrPW2gkH0+1Cd$*o#h]A!3M5+3+fA,H#Lugqu.##^e*tKP5?EGnUIu;]!t4EN11(JK]LG7*CoK1/dZ`WPDCOQOMb$ejaI`SXc!_M[-AlH_=WL_-r9pXkG/F=:L:7f+`URZue=d6'I=?<>%*ehq&'\K0o0sT@]@kMj$E?e3p7UO`%PW">JtFk#)_g&si?*2X"q,'?W4B5'Z421T3/'*K1Bq@m*9$,6hlPu3.<c>&_BW3TL[@bS$1u>b7c&[!9e]mElOf\V^$_*hX/kGOSX"aj0c7H.3;@!Ofh9#*(E1qrr79o!3AF!qKQO]A'kWb%]L2(u-"-IYNYn[`d,j(8.R!0D%jN/W5"]qO+YO%=[c7abOIT2L]`5WfDbAMRe[FMpt"DE*=-938DMVK`(UbC/[lHtFlnepd+^;`/IR:V+R%;3Pd[9;M\;5S883fhB%Bl;7D:ZH2=oSH*6s?:ToO801X4MLe<9-*&ZJ<)1ANdq4jp/:Wubs9poEhbg@QN3:UQ2%m2uh$9T@;LO.W)`HD1K6-82Z.?X\C4p6*#H)2*oJ]Kh\%Gl3uK-'IP!6E,O&h0HHd]>JucO+-0VikKga>&W9KfX,Io?V`Ms>:CV<VXkph8FH>KGeN9R^l]1"=Sh+s9_r=6oWh5pr57sS&Ut&62B/IuTUE)>D8YQigM2LYGi@tM?GEG8i6\A;:0REf:PM*Jl"Z-RdXBkdol//(l#6PQt3UP/b)WRGQ1,dJ8_n2o.lC;rK>Oo525NXd;-#k^Al-kk"D1t\P:,!gYQ4OihSJe>ILB1U*e#[<UDS+N(3EZ`IiO*SK2JjDZ>om_!_82"n91d\:i(>"B8e>,?,5r#$AP^b5R.@J?I5PkKbW6`e4@q<u=DHDZ)i^(n4b6do1)4[5'@[]jM<bI\[a%YTi3k@ai3UA2i:Rq;-f<TRaJ(Usk>B31o7.qqEc%6em,Tb!&rOh86Y.,QS"UVYBIgH"33m#^Z0)gGM+quYpE7,HD82soNJOTe+jFr$<nf%X,sN_aU!9uBH;/k\t'kLB;Yum^=9WkX6Ot2T;6\mMB7t316q0itQ"$C)[HO$hn"jWQ`-W/5!MP"]9:Jb^g#U3Vl%n2M*W#W]^*h5ZgAR2(*_!sBdD)VMoW'tB7*9mIQtn4q$^QL)0\,@hj:NW^#udu#PCK\ON>RO%6uI<45DTc%6k^=,']%8Y0YGXff^;eE8iAgk-a`9&7Vf[P0JQ:][Z7fle_%;WiNa9T3ObUbgH39sG.nVL!tSGR1]:"OB"H>&G\$$\'SjX;&bYr\$Q0JF&*TaS1nCY*.e9Mq<[=lEEfupQ"^EG44sIi[1cQUO_rgq_LeSD)cO^;)Ehj^>t"0Mno7pH\KHp+OF^&5Ij!_P0SS7+8TIT.;b)_/GB`6$JOkLaJ$@Atpi&+f46faE]#)%#R[I&rHKaI[=:Mc!1*&G0emP[?:`C'BF&f25Iu^QY9EC@Xsg5*<H$ikoc<n^!04]?=(-ad9:@1hn`KU?U\W>]qH+1kC^/9bd+n%oFi/4EG]IsaS_7&"H,0kE/h8eFAJbmqSh.N<q]PKKPA(^tadh9bXuo^>^Pl5pZ+>'cB+<s&^T]C6aI(@b3rd%1^3t1N(D0m>lB5Qs@D,"p3\o:4L-e0E_/gaZ;>4Kq:fIpE/(`EtbOSRfQ^L*Q_)JER2D)iWcuZtjGSV6a?8'j=1co;AYgm=,?l0:X/1RjQ$B)b$m%2Rpnf_*;9&W!W!@tgh?s6oprp$n:j.7boXB>7).S"1CMjA7QQGUq0F`qDmf"NU`G!caGY7WFe1_+?5_DPmPBiWd0Vek1WUGSsh>*648MqO=_r&RAN[_pils[8k?^=A(K2M"IhiYJj*/0+YnZGeC5QDR9qhd,HK\9]jSk/NXu:'@p9\ebG!Ou,'L/bG_m%M\g_T1]BZpFA6Orfi9P\f$,MUC/Z0;QQ$1KSNAa.SLrZPGK/N0+_h/1mj7urG+GCOR`Q]&PCbW'X#Q.>eC<D?'$`'p_:1%=6g<9KCRM2CQ:el:nZ^Sl_hXC1gjoHZ(tmmokAjGR;m;;@Q0>>*ar+s,d^H:RT13`1&tD>Tt7PAmMZho!^":o3Y]!doRj]Aq=MCqaBVu,.[Vbr:OEBf7jJY4HV6dOIIWqn[_-o7DdJgDVXA/*MX"?rXe8;JMY+*h"7T_Ysl5.$Z^#UN#iZ[[YWIi_Fhp2U!!*m&J?(m?ok5jYKT3f^[u\)t-`b2kiY\oR"o\44^+32VH:m=125B=4CIL[eob1Zpo3X2i>A)V,@ZM"5@#bY.\Sm"uEjVrZ$$<`3l'[Ds)D+P:ZO`F9_T>E\5;7U">luStN0RGjEeTG4Z97o=YP=E"(OAI%15*M^=;.,LEY#s)ke]TNnUa7'IB^les+!B4FbM=kH]:&,$##DlA9m.K?4lj#B?t/p&Z<`RJ@X/QD`nomA9Q4`Pt6$k6_V7s_kF.7X9<"02Kjg(Y1rRK@,)=2hKoBuM[lc[=A!'m32NnPA!#ds!$*QbD5t]PE4I8H$$pB\Z?7U^7+sk$H]:qE3H6B9A^h#U-I/etZ(Vq2``-c5iI)4'A(4nEl!uV'F^Vr(r6]s"k5.@?@Q(8NedKgJ;<fRS9_;DP'[=+Plg@J5jp9L@Q%4($?tK--5YX:*%WBF@4"e]+<J'PH/Xd\elun4?d?-5fM%b'sH6[_^?Q[/prKT^WeF6,NW@sd%niD1XrAkg(juV'/=AQ/Mu@mn;)]Pj6"SBMX4RWqOV\D;Y<hOIaUB(2WUm;jmN&GDU5uQD$dS3X-/;CHhD<3(e^o\Q:t?nif&_TqO"1(2(B!g&&O>dViCmotAmsUs*4$Q+70oANGKGn`1(><CCG/S?J()i[T8k,+19*`Xo,.W!VBqScXCZiHA]ufTQ##C5ZUAHZ=_0n>b^,jTZ)#jj?qu1$]n'K]CEc.-aV#l;0Idpe*\1S+:1fk*7pBMJ$-/VPJj#I3)6PM[ReFm>`qMbqG#C&Id[4c'3=F5T"CY%V[>NNpBT&UiKP#AecOY/.F8J5]91fGTIl03i5Iu56mtSG`1=@+B]buipknJe$:&W"Ak(?%#QGY)3geX:*iQe+*;!irRm:?_+tqsSr'Amh7#.$F3GH?ABgRA[f?#DL-KOTpYm#2('ZQG5o7&fH1+b=ChQKN-+a([*Ac[Jrka_P62(i-!JJ1sJEM@]0EK?X=7"Bia-H(EisCOeW-j.E)Y>!H+o8d0lbRO8[3,sHF\-u#K$-7jaQQo:@fB2U'%Zc!X3o^^u6%p-4"t*iHs4!Ze@dsf:]33Gos/?eK3V^#;XFA$jj5LY$8>\&t3O#g"$IP"$sk;"W/7ua]r18\6(N"W$9A[Sk'/j#\rM>KCe$!LpuE'V:=jkP=oO(S%Vl267G%f&*Z+pS!3$#5#=lZ;Sodein9H+kLOI&PTCJ707JTc<c5?@e0:">17KI&t`*LWHIV*J"[o4YdKf-36J?f?ruD#,hA.quu:ced(E0=J+<Ui?jB:b,)Z;Po/'_/&H]P_'9c_%P@2u6?oQ\pEN%aB&/OXX5MRXTN(O&>k8!h/BtHrQZjNh;]':bki,D%.r?dUid6,DQYeC1_a!A[_J$bhK?n!O'=eSj\,bnTgjaAj&,-C6Ug%bJmoHNL)DkSt!_pN9Tb%>m?&Aoi2XSP5?^&f&g$NC>q,n@'i#L,bbUg"0F)dR2=iILtZ`l_-mDTk!6l[!HZ-Dh[Q(Z@m[-MJ$m[+<ruJ:I^ag:n-Q`Zt?-qoq(G6<`e'6;BII/K/^O3d3*m%jauX&eG0C[TCe-%4*biFn>!atVj#h>SCB$3\PJg4^A"Gl*$69>;R=VQk_R=F>0Q`1b:p:'RZnect4Vlir7=P5D<Z[r+^i+RSG$DsHh"l>^L.e4`1)0egQ]uN`FTAP*f\J&U$FX#"i*OWN`o=$I<\RUq=Y2Cj;@2))lEU>G/B8oI+s+1iRQtTkNJ5IonB";4)1ZI4sjlT&%Uj'o]8jP@_l=@((*M-71n$;(V:/[1XP#*508ET!3;l>L9>R/d*<MuDg=Q-FG[SSq(-[V\#G8-$p`.m'cri2o.Q\OVp;]YCjqE!YF3Hk\\<^IcD9'?%n=eM0ph?di;QV!jCAooOoD$P1As@27Ftncl@/YYb0SWP2!>7q?$t6&Rb5Fr2kIRQ;ApU`>0C=okfA&3D&LJ5Aobmcs0!f6A[Z]d=b!*O4]3:#Y7N[FE/QsI`&b*^k\Do"tW[d%]c/.taTDpDWrR#@c)0-nCU0)QW^mMW\R(_WU*8L`=T+Q3;_[4aJusQfL`0HTKAg:-$-D5=R/#/CgFb^'3dCG)rAiO)YQ<=spRd0f5j7mjWIQXpc+)P;td^m5N1VP8\PfOY@m2%aJ:/bretqET\^/OG&hF>Gm^26BCuJSpe3]-WUEi(g@eOt26*lV(+S0!(7m>\*jRk(%)JIDYg'C_S\RgN9"a=VpmNGo7fXBSB5<XUjN'Z>%=3JH69H+h(V]dh&1S<BC\t$5eoARa>F56\NhHVu@9M<EV\kGW5$"gpt!4;r944=7c'5,]b;5?N-R9VnuYN9@A>,O9`V5P:i(>n3mVlN94GSBg>U2a?Lmb%8PQBbna.@,s"9IfAlXf(UrZB8j8?8WM,K!Rl.u:"qU.Df%a!R?le$0-e\2'+'d:qFnl3KtnFmAPbeXC'X+0=37[TS!5&XB!L7=>ZG5&0pXs0i31@\8`B9JnZJ]MHq4d@8C*\)-,6*]]!/T1K+OGAl@+IC4DN%U,ns*2[kl`8r7j<HnU^,kefg)#AF7IBiANpcF$Z5>+3D*Xl;lKl";J!*4bs1102N4\iYjAQJ8o._&-kW]WFQs*tp$7Y]*pS\UT$NO#%T1h'&Rd*KeCMc>3T2h"40r5&_VSK"9Clm*`5>kjlG-NXZ:#onLXE$.I`L6k8:4*=L#qT",iU?`iGmtW./a%\%3a]IF=E**SMFe^]\II/9cib6Mt3sWXL;`^[0I/IK9W4l[?MjhN<ehr5Fn-5\)p!b'n]PXl9q>SR16o"M@-e7mh&XdV*YVMhKob-4cu3990*?HnHFVJGW5W0a2`PJDsrE9$X,9)'"Ji1Uh8`FYW'9E7YsUK=p+s,8[@0Us.Zp9ek0S4rhk%hR@M0TNQQs@``G7#Z8o==r@\\dtR[WmA=YlP@H^3b>?)TNms`kHBgm:!k4'1E]IIFNFXB1P$H;/NZocQmFNQX5:3BD,Z-TUOe$5Kb<U#Tq=.Wu^]ECQ@>Qk1!R)ZTQtA2XVKZk0*d7hT**"0L@"CS(`+2kS0,\tH#Ai$l85loG$_`eh0bljVnA9uI._WQg`UGPMCD+VEml[MFgp?8o.UK,jC0d'5hU1JL-D&G;;PRrEV3Q.$hgm\4DoIs_@lX2!aL8+'*5oS=m+/_Y6<\r^[r4M3-j0DST>Kpm8"X[8johg-]6m2r*bo'9tuJ7C3I!ei/8U'e1S1!1kSLg2og$#04iR1F=b?l*ObG6.rM5b5_N.1HrV14s+u?'9d8?O-F&PkXf,kVp()Njc:$"*lK%$TO!BY"8n*K.0`k`0V_03To]Z[sJLYT$3n0@[2I5\J*/q#+Mu^VuPV>se)*+rS*=%AZtPX_>dk`\DX<aZd//6@u$+i7TNdX1\:7)]^.jdG++bYO1nb<EQL:kfX)04[1+3jbO`LCQKfZ0a3%fTG%pN<o+@P+Odi(t?6aG7hW->Og'BoAjcCVU;L]aBFEOjYM)i^+B`UpRhY0)QV-]ip**&(eI)nR3KRd1c..CiohK[>\)p#S&bSh)F&e)d%bT.H\qmX[]^ciAo,[O9_qHn,0IS!F!U=$.<Z7p0q(BhB(5'Di:fF)>6@7#!6?_"JF#P&rddO<Tj]Yq&W_ZglNKYX/Z4iA$*t4KG)JFekRqU&SqIR#6N]h<L&pHo&f3^8k!dYo;9l.@%bKcd[Ud.4O>DVW4]Cfb;T_p$'(dfn7_9oCOh.eTD.'_k'WIf)fQD#+9GN8YEM9^DVgCR0loa35W4L7J1beQ/IW+\r*p'^3."3&&:?@A5BaBA>n"R6nGH+bEif:US^0h-"^ZhBnn4kP"DY^"V9l"l>jj<-^;SQgGG;j":k4LT_a!QE3iL\;8uMZO\5UMQh[3]I3$/1\!QMC/k.>pVl\bUk75rS\EFqJf:rh)KH7p,(O3>mR$"Ou)>K9!Qb#,+Q:JcTICjB3Fdb5V%o^VYN06;7,6OMm11tjklmC]V"05F[VXs="F]<s'CPt`nplXG]8?I2`V=aWn=$.oi/P;$&>?XVS6Y"N)pHjK*<GA#[Q8^?LP\m<M,[Sj$$EE2GTIV<,HU,@(o95:_J,unU+oL8]&D*KN]?/3\eT+BfS&eX&"J=]u^=n"KW51t:2ZjShY&[]bq6HR#=(+4enV8/5]cTZ0oZ+[rooMT(J&TMr;Ym"YSq1biHY%it^m\$st&g\O+bOpL$"tP+\oLn+r(`_D:P^!/#7m+4Di6TS1dC>87R_r*"(K_^'X19l8VNnin`/n')>^1C%+F&KMNjFgd'ia4H(XV(1o(KgC-[pWo_Ck->8QI(!r)=H8`L(f<Sl<oJEJ7m!YR+,B]Hqu;gK%&j190V+T9Yuo),pEU0_rba[kP5Td)3t70o&ms*0Z:g?0Ko>Ab;F#a\-P#91pos+u0OW:%S,tCGN@DHf-TQMeP98EAC$USJcYp!T[&rokf:IWU9uCITFk&8$-?H-h&sg0(/!1tAD3^Olj.[nEcD@d"C*:T9'J#@U=Kpq^h/o8#S0S]qoW`KLAGA@8K8Bgc*<GLhT,]!,s@rPAU61(a#>@TX&SRfUK'heAZu6Cu%O_`D3AN6-`f1DipOU:,NSMooJsp4!1@"]EI(6nlW,nj*08OKd8Gt4Qo*Th9WMMBo^`,ca[&'LW;Y:+2ft;E06sfg;8d)g!rU*\ghYfg:ZeM$rP@@G`Q%pW`jfsA\hU=-9t+JPon_SiU2n=/Z(sgE8r)-VMn\$5%oD`l=ssL[GZ>._*AH9FD9T:!g4oaq,_%H2_=0+:1NhG=ZYoi()nE$PXGs?/0an>#E`mtm`iouLF#<c90tYQ@)4jio&XVSd2K'H#/d:]H;W*nRT9sPuuf,0K`I5N7#/?S9q.E"YBAsaPbFb-ilNn-IZEn+kLPanR-N=fZi*$leC<.#Qq^;@!S4N$Tjp<nACet-?Z&B/VEVaX"iFYZ!C1j_E(Io-s>0Z:u_:E+Nqu^hhsMp'C]]WH6OGA%Ue$#K5!8YGW)A)oOd=hKEou][>Uiiepa7:D:3fT@.bQ=aB'9(1[Io,1b`jg!qBlj[e$te%3l\Qs3Gr8ED7.k*(4nR.=4[mP27hE&63f:kome4M7U%WI<WMY+MMA'ig+s[I2WAunj0uY@V\h]?k9r.?W^0uRYnV/2Dfn`,PT[0;=[A;#0Xr<[lGIM=()NqT8Mt/`^P^$0rbeI3c-]OJ='&7Z_$@Ols0n!2a_pp/5Q\!Rm\<El[QoU+h_;?VC`%I.mKJ_I-]XQdmh:k'gC+XeZVBfr`<+bdY@l,/BmL@\2q0I=j1PteOtHf=Ir<n5#,c#T>Rl>.7).c%kt/1B+WabD6#U!dNPU'T"k`YhO8V1Hr'/FrT26$9.j#V=WQrPO"BP8Ks:4qp:JgT.lB=;Oh5s>s=/_uk?g!OH<n>aEn>VL$]0)G8LlF,:J,C%NcK*<2LH!B*"uJ4sjaMG/=Z:eI3#^."*4O&4KP@h^!",CO`i1c/OR)Q&$H3#*'&DTb7&)Lp#UF5ro=LAel'?rYBV&^>.>a3n1hUc0hLa2(QPH=W<kh<oWu!mS-_"Q'HgOb&l`(rRjkru\fM\YaF%)4"Gk['W'oi[QUMn?`4^C0<j+42LMo2T\^6M"#0l6mk<>&t+i$4dV<n]ftS$#Z&(uU1Rj-G6/:nW.H!*&Y51(iBQs`Bic.;bN3Q&d(EAfdA@\6UO:uhng-:)a4SY>`f(EC]N9?P9313O,7emNU"22T!"j;.^pL-f>:XMnKII9VN"dpgVfZZ,m[R3KfUac7lct[ViaKNQt:l!c4n/_h<?g,Fi?3[LqJWQmN[=km6:6^g.-lPb:e9([qrJA!N<bpX3ip*'SUY1pq]/peW3]rhhIN>U\7bnJW2?!N8!92K%uLKVrhW1/D4t8eYWjH!0VL<A"Su!@'G^$SKWD,GUapA9>g4jm#`'8#lU!?k"hW\hHMc@[/NHkN'Bh^7MQ"pqJZR'-PBY\Q;*l9[.1)s-(Vk)!-i6IE(sJKiNaSq/@j'`PPh#?Xd_4M4t5BU+GY_lmOI)dFA6je/s2?jV%>h9SD_c5M/.RUCWda'hRgnLcZ`4?H.#Pk8cM!_>ufU@16=s4@.&7)%Gj_0IGrY6DcI5Zi'/]t_`WH#(X&hmo^h,nQ#J(Q%5(m!p=?agp*HIie]@ELN+PV.7oQJ8J;d&!Q%G>ifZO#P9'.$4"brU@*0&s)H%;AT)Ea<Fm>b\6FlV)0tchhgV^U-#dMjpelu:oDQ8niU9!%qhJ\\;6j?oN-qb[A9`):KOaH!H**<N=a;h=jK^@W_%l$'hF;4&>.Cqs5F2SNAHik_cg*Go=uH*j1Ln8"lh8d,)J=jgeiH>>l+/R'6.c)5[9):bU"X4#JMC*#2uaQT\:t2Na0+Fha*+h5V8,J%\/)>oD65Y5%KI<3F.'e<bU!T[8l$/M9L9i_ms+/EjOCbREGo"@Onn#0,QV>6iEgN@q7+LBnc\pMCSL?l+#q_D$cMi_lK"`2L;=a-Cp%J^6K!WV@Zi/cn[bbL@?#+jM[ls?W2q^U%ijO1eLel1pG_V8UodRqp;c"3fecKDlg:C=l9mAjp`d1j=5c6"`^FEi%$,O\!FXlaC)BGVGAi"MD[j&$:g_FC)5:6hfuC.qCH3>`^fR-Ta+0opA7$0WqXXDl^tcHmjMQZb2?5'_l4lM*$@Vtf-63hQkP&GEDWEo9"F<_dR+>A2s&0h$\/BD[fL"$/SAGLi(p7)"*s_"MC=r2KqK.j5##R"WPU@2'6E(rp0-CeE[_eEos9oO(J25_>A6pf!N9]>#4OgjPWW&$37r'A-)>,[_8n9jri[,SZ75^9Fnt(A3N;n#DB[0#Y^(DH*N1Hq)Q-SQEH&lkZ;]]@N.4!CU\Z,B^)$="pTqc`eNc]BB8HH6YJjnC*Bp\9<uY)E4(&Z#!(&da6?/[?s[^kUI\r4Xshf6pDa!Ai!L_e9V%o#iH2uaR2`[TSWu$"%e+62t@F(Gr^F6eG9&1=Q]]j@0lY.!4o=5)*N`XAXrV56Xi7H$&$4.1:UsOE#s/NIm1_\lPD6ED"ek-@u^nk4DS^8aa2FuSXWmeH'ZXt()*(J,^*kF1Q%A:0a=t,p7FYfRRAVGNs1DKS^G*\;;I^@0rmfu]-/^L#aH1\rZ-du27f928nQFT$=!_0&8H&D[$]FO/RUe9f!H;,CZD58TLAFO0B;MN&YY2MDUX>p<h,e?HDh',)Tb2Nc#)SPHRls2lOT6Q-Nt^1d=4cL!&B2R@C]f8g"8YrK^C-GBk9W>R;uJ?,O/o3H+l<l"(@6!5XKL:*DEtDl@:8^d*]NK./K_1<I,_>oZ+%\)"bU[#Znb(#/rGZ(Z+=6][2=`Uh`u?JDl('*nOi!tu=Ts4G5&K6lhlU@&*$^r[:8)F9VciQ#;9"l;&Z%^!cJa+gi?fL"!,<eAk@3&=D3U)ph*^/Z!N).kcE!!Y\+n%Hg^n^s4pUQ<As>'h[/%6(AUd=M:2t,"'_Dp\.FRDh'=I`7]L]Z6`=<MOsKaq+8;\a#,8-O^0KU(IeF+G:O;#XZfW/4Y,QC=nCQ^!%^%FHSB\=prHBM$Wf#1,::NO7`H7Uc40^D+T[MI"aDG&:Zt$.2#>)=f`og+EsN8*m7^HkdEN#bm2:DsjaFfBO5F(id'7?LmFkZjr311n1/5npgUue_")%@;Q'#lB5fYTTEU@2/8^=?Z9rI\!\2D*naJt,l/#TC2jaN-n"JD=l),cP4d%n^m_XU5sq4,J5BJCh&\LC0B8X1HVZIWO]u0oOG,e?UqrpVoItZ8#3B=RZujjt`&2<L;GKid2Uaug3S=aCaJFR,/<-q3l5W2rQ7)pceH65fe-BI1YrfU+fu@UhZ+`&:Aa;Sh@&[Pl;?k-ADT6ITe"i@$0;\9m_LQ/Se`1l/MMW%WLIkj)QgTt[WV+G8C^E)M+3!H[#%Tsf-V/'/1H=n[%k'1U<#_-MnMG`,H1PdO^aISC>a\53JnnFo4#<e1MID2a3AN+;O>nu%uP@OWp):Bn;BcI2DRUA0BLH<!eaNp=9'DA,W(#Kes[7=(d.1PbdU7(\"<gG05C5V'^-;re&oGJ$K^PEX-k@nr5S2bc?AAli[R*\?S\LM^04MCuZtK@(IrrirGmg;:KaE%54Ubk`Rh56;iWW^A!,Cd#0(A'TciN@Jh\tBm]@S[rS5O;H2q8difg[NUn#Apn0T]B%XA-#!Ti#qpC[cZM>A0`O4&k(^J,Jh\7fo<+T;+9A;956/`p\iqQ@.aUjddMcqYbc9smggf23$DR+LK_2/$ecgriEPdP:DIpIW_O^A)I-EG>%dB/<7>d+;h\Pm'mGOk*4IR>.-UV"M\t_9-m,]cBDqo+92WerQ%#epi7%Dos@iG:5J!o\2@75qaNSWG9+R\qdU9d;!-V^\aU%sf;Hm,)q=6P)L.XF_:Ki-6!L%l@LB2ei3,`i\\o&%=3Od95%\K5i'R9RD6k&#tfcAnu+9+M=p=h!Y#e$mMF##3/p:nFojA*pd35/lP_Q79W\c;Xd=CJd4`Q2[$0G66X5nC*)nRZ_;63Q)L+L2O25T1IC/l'fg38rNF+\r5;Sd=NODX:OHTQsmIAJBn^@3pC25j\:P-%TQ&i=7<*2K5UJ`08Kq;*=3a^Bj+Sh0>ALtV<XV5fAIl='"eh?ukp?a;uKEQD%.M#;#08#/IS^%f!OnIIS%:(FZfXP;K8j6UJ97X*i!2:t<&7r^KV%VgdjgNQ^5eRJ%.>HaaV,d@7:3*`TAsS;V#X#FM7),T>S\^<ZVMB8r-MF'(#$+3=B$-2EW_=Dj&q]_8@H;B91>T$VP`WLP'D+]gq"5\=Y>GWO4B6&a]N&gWEZ4#P`T=nO,(:03a,DV^bPGg;l@/8aJgI[Wg*8d&gH+m$CR*B*3s9Pe#/:)mV=p6cl9(`gJk2MkT50(0r@^aU7D)/1?;lt5'e;JG^%W^<uC&Bq.:[J2Wf)U'lU&joq;t50PNi1Q"Ifl-/C)2<js>:n,/P#H+?1qp]*^25PO5OR@95&mul#Z!/K*ml87Ri,TSBG9A0o-du+/0Gl5P6cE+kOko[]E/q>$_H_<N"+XWXH"(<.aIY]oWihm5\$NZA:\U<m3I<f?M[\&;1JipF;\n@O0p/>KuMPdlZ/!+qrM=T+V*.SI+j>$7`R@X!@m!on_PHRFlbtk2*hG.#ZI6(q2Qh;\qFgf:,p,fSt_rNs*2(+8].`X5-P_Kb#1CWr:iXCT_f.(e:qW7GELn-F"6X.0i&gG]cRKtm2&SO\\Nbh&U0e<(B`,M.0(."q^!\#%)8Ej*Eg*M%D!W!\rsYnsJs2e(![+f5fQ#M]IU`eTf[VX0:gh<,pU4k531#!r+6(8DcRt#7B;#r[MZ45o:s0^fMF"iPp+INa"rkWERRAu90*ni<)3gbJ1sfYqNuh?a&ET0qdi[!^DSKKiRTXt?52.9R'`\pR+Bs.d=<S-V.kiAju4i40hU8D1c4a#u[:*VEuUKggd9*Q[]YaD,&[Tpa<).'U.;5B,Z]p3UPmll0>s?]W-lK\b/JmbD0&-hp#]Wm\X,9qG[a`X@@3+o>H/$;W$+bt%>K!9j>%j*GDpq]n/64iD.'aI?"tBcP[U_kh-g_XV/ODEa[1l>_m7es[IbR_fG(.h0j&D/F_MO?13!Jh$AQKXS^q*A*rR8:lU@Bbj#aY@)-T[!g%7/jV4Z;RmkDooi\+*UV`Z+07T8tDJ"!*9g*<R+A%Gq[pe]_:-Q+P[9\p%V"SYgdm`=;Y5;&qLW9R7D+26,S_Lsq8G-c^8SETG8;O+O6h3`YdRF@efgoT5gV<N;U@FmnC8KK=?;h=OS]En"8]Ifu*a,GeJ].EGLrXb>NX^<m&B*6Z\UbHQ!ADK4ofeTT@5kOV0]+1/VNQX#-=m*j-+lcVut>l<8_"Rmkgf[jBlZ`)fZ!;[)5,)_)g>EP;NtocMdr2:V&(SHICBYNIHOiMj2-Rn%NL'*;"DF3ePEEqc'Nu?e*@4OpXhBpM49<;;;9.2(h0Ig$o3nCkF:kPMiiAi"XF5H0[)6$^n[)qGEK`M@eg]l4Ha4I8SrHmK*9]!7)6#JlJ*,Nqp>tW%W5<D2?:GM"QX=G%;(U&g\%f<V'4Pj\NV;\2dkGYFrFO[_k*G$dM]X?+-tA$aL5f^=\PeJG,@-Hf5GtudWe<M3/di*ae9DWMduhBMk47TOY!4]<EAEW&e<`+:BFsDDKts"(`[3jVqJeR^Q[,\+OT0'GD$#pEG'"(%t@&C#2m?i:Lk0iETEWSHtW%S[Y9W;/9(lLruq,=Sd_=15J^CQ,-S"-K`D5=/4WM@Q56c!mZMb1=&Ke-h+H`>B8G69gV<DsDkC,njUI&_IIF#>u^5ObU<h?"f,R`6c(Ut*t*8gIA%=bmnKNK`TC<s'PUFkUZqCcIs6/*2(M<WVatW+L+#jp6'peTGZ%,M&:.(06dTkpj*J$O:k3r'$ibee`F$JJ[#Q@h5JR<FFV^pWY:2b0l4<RJ)3l@"ECL&:RB(3TG<7d!oZS&2%da1f,dGZ)\]sfUJ4nUUHdH[*7L@Wr]1S=5Z\[aHpW:]El*VMZ[r0pg_mu\jNZf7YZuo3utVo<XYU5T4p<aRMN`'OVN2O=:fXuo7ZroDsc3,tND+,7,hB$)f;7;iBn[j<H'.?R%YhV*N,MafEE>hPKP\MUa%^o$3DqHgV?bp#/%'pr'^2Zq#F+n@XjtlCain5<QN(P1ca61<\a_L-bD]IkZ;QHMSX,hER5r,GG+csnS1)RfIp5CILY`:;a`:%-B@'VBd,kT`m.h!:cV9=bpeqa6iUUW6C\CpNl1^3j^[4ifh.M6#N.UJ)iD9^;m,hD/04KF;WtP^OY4a_gKIE7D]87LS]C@3b7b69ACgDP_(+WU<CJ*_W"j9JKlk.L^9oXR*gTPnr<_)g^S)`G#-c-C>8/;5Q'NK::2E8cV]7:X5[CXEMoF=dPqEs5AYjqi%&O9@t%3cK5/GfJqJ>C69iMsF*Z08N]6duSi=gfS=iL#-;GgK;8J3(`,0@`-+>\(I9<D&t[+p`'F`hj[)2<,Sq;r'AZ1+ca)*jm"N*'Y5pX1Kq2\f!*[Z2(SU(M\Mg\6;\2-NAPH^NO,>>i0_"CF^arl6VM2.lN.C2-u?Pe`=4rFL#?N<c`]_3WT%7W+1s<;%+?eG'((Oncj1WB'?R0R3ED`:E6FL!Ckh(sk@7_'fHP9#oEKK$gPoLY3jl%IKr!(thnF%5%Hg#`*kEZ%FtP+6S_H4LQ"4-9Hsq)m>Inc',+Gp>?lEN0m8lggO_*AY:Ki,Z=\pLF"%&C.3=AqJFV?:F1QfK(.\VKW2EEp-5!Xm(L#6+%OBLRN3GrrRZog=@2lkPRIc5\nsetIiD#Atn-fc[sI`q=,'!J!/&%%I^%Zh"gn15qB6Z2&,0)"JpP0(XcR@W(FueeK1Dg/F=*a><OlE[%W6J/kT$/f8j#-98kT*'&U][c-1:LdSW3!CD-[QZitg:p!%(I\UZ'GJ0B(hR#^;Gf#r,roChiu<%*oo%-!blC)KQ4tHPXE!%#Ib9e*h3ViRfqnZ'h%qm"m+-L(cE3D!u4qpnHp)*PA5?&nE8fef71E(C;6^)R%-QjlO-\i"Ls:NhF;^Ui&K/'lrMO':.Ud3E?KM$=Nto69uGKn56jK2J3bN;X$[mSSY*]Ep)bjm5X?+D]/N#,FsT`A83P*2"SN>h<G[/,+A$#J<4unbSPgYJPB's52DaK$d6c;%$)B",N.W$iT!g93\$CKd8+!EKp'%o*6I1j*P*m)M_oF/[+n!a6\`XLV`.,iXS#sgt>U7%ripB+L_=X(k1A.3.`$i^jc,FtaTZ+:qK^MSG(!9%=NDUhNGt5PZE6B?J>CS;fcipmcOaUP3`7J,3dbfoc#0";RIQ/S/ZW?6]=G450l,e,Cn2.<)reJ`KNQWFqV0R,Q(bLW,+iL/E6r'G!q)41qf0)aFQ;QhoT">E#fnn<_8K%H:e\fuqVRSgpS-?'N,L-:UWiJgXU06`9lH`IS53g?S@'^u)BpZm2G7m8G9sF0m[='%1_[1rm?&(Al;hJr-s4JN<"m(g4_cG=JobcH(=I==f!8C*7#'$+dZ@#HKFnPkaI76"b\ke<jF%9?\k_P,9ktNo4XM<ODE+'(oFZfJD$71V:nbHGJT%37f.$GH\Lpm&S1R+e)nSnkA1toqcFY>;/[laV^A&oh^X"_p2CW^"=kuuY<(Qo^%QUXae$]Dp[rc<X@CK1K2+Yjm\[SYJ:j8YtuPff*^Hp/9oO#0#2^COq_$:VNQ:ZHL30_nN$Nb0X0?k1$LGr#2Df>mHD6iTkGE1#<@VSk"&k4/"tV2!e+d5H,k2%"Ho\HgEG/EoPLMu-CiqmX5Q]SH.*+%@b4.c:QFe5#dI2mDfibZGrFRDQujXrTiWSt&s'$SGr*T2O$MB;k3jJG6KrA2?!E5rg<`-/:f9jc*kl$7=kjcHIZ*:D4Bha?1'S&l,9iUYkTacZ7)8W?=W`b?s[\:3_'2%'RZTeh+&k"#ofVrnMV'BNcPE]a$*h`d!?GAkp&P,-Jm<9uK?18$r[ABLuMs0"O9GAj)tCM1fRZi7Idb@G/meOLXg[HSV<]*k1R&Vc<r[^YTOglpP>pOiVTWpLh&#b^\<DK&3d[=kMgBlK'SQ>4U@EqRXQmQ*.f9,.V2Lb:Jd&BmO'$QH`eRmK9[qnJ%D;<tuJmi%Lja.G&7"%9rcZq^Q#"Fop-LZr@P[hCjr@IZb.HuNC\\L)Z]1u(,2l.GYA)H8_ED2&YG3:^Gj-u^#5'IHR?j%X6T;CgZ>1.glp>/s^s8eEtsrti/p;?<BO93"a<-%A,5j\3'2_A.C-<VhZaB01'*kG<\iW$d#q_l%XK5`U,D<MR0d4=DpFLobWA;^dM=W[=Z%1Dmc^8fZ98B/US;JIppR#2u2TprNNe#$Uk/,d(KPhPUai#fUPD-ck1Moe>"Urh$?YJ-<HcE(s&$D41Qf<s8UFUj9IDeeK#?>[4m2+GP[e)#Jr"NC;C%*3nWPWLk+'!:p&$Co(Q>c)55Hf.spD(<#tY&L_9#H6Xu/M')Aen@J*cu%]B;=<I*9%'4qQbu5K[b2aY9Tao=R)4oXL;#<#FV-cH/i,"$QM4_PH@JRngVThXtiOh9$5/Mlro0I]l=LpHK9(a8[b!_,S%4Ya-$#mcBhTDPAmN/S4'oWoHGuph2BQ>n]$>c/&--3K#VsF5+_<N?S;h.Y'kBZ\*J37C6:oMoa])j=oabVU.6;Dl!$P5YFker*csab:Ru.Z1`8@pJ,4bDhdgf5n;>iR-<G*fJX)(e@@;sj-EL'`%j(Af]#T".C2%iEaXltaqktZaUMgoIn6L*6"\CWeq/k2DXoo)8M=5c"Zng/KKp,JAMZ6Neq;",WV*@.LM#FK-"2>1sheH]h%J@k8=Q3QjAeK?m%H9Db@Y@pmg9aIa:N+X^2jJd2D,.:/]BRf:u]jI!B\)T-rXN1-<Hl,dR/CnZm;"Ukc5l!47];Fa3gK;nnuRXRfR&j$_;c*UgXDSW!CU+r/%tJ,($#\@SkHG,$ut;*K\].Q6uq@uIS%FL<>0Naa!IDjsjGDX/Mrral52;R[&!]M\^4s?Q\`27dH7Mg:h5UUA-DT&W\`"+PH#"/mSclp*$P`#84,4DbQ6*;e=:g.Eu);+gkTqtO,.RbBg\CL3,W0U6R:AKtZRnh9A:6=qDB]jsV+6I^]pdRY@*--#+=u'Fr&j$:a*sjeUCtX4odI@Wt-c%rZM#GkiEuDTB$Tr?F^"MNg4%u%Drq?hgR(,1#2<Pbgt6GM@2);1Rboh]MHVH8%<qV;8g,("<Hg#gN&W&YY1gsKBgH:lo(M-]RheRPtjrN>'HoDIrU>RPaaS/EMG?DuF;i2H/mH"Wp^kG$G8j>DZ@eTP6`g4j_+1mq)`^^`32Og6SqUgOLdr]PX+6hiVdIc!PQ<A@F\IT%&N;rTBUUdTH.r7#]=o?n&@?4&'Qi-5Km4jNNN5#)>*r$r%rS9<5JfV<t[D,U*<GgoMJp7NkI<[6uglAs_QB'5kFPer7#=\AG5M)ei86J/QS&_AjgK#DIc&eaQt[Wr?5^Pd>el$\ZOr"XR%f'dkAoZ_7pf8I#7D?]XXkCiaA2tfOrG'_!rO$U^Aqo?2DAQ6njk,+\6?Q%QXC0sAg@!&S0WnaN@cWu4S1Wi%/im[9;t[airV[H[OcOd[%B$A5!C;nBf/n"<T\R[6.&&HjM-0s9gA1+e,LS;d5PUUt8q,K>F8b$Q<qd4h1E"<>/$RaT;I*Z]*$>Q"]l7IgR/4$O)KAJ!u^6U$0H>7Vp_i:]n:@8BsKKbHR=kU**&TL`.Igr=_giok<ugWBZ34DeNW>@^<og.9m$T,?-%Vc)"Y+`22Z:m$5Fa6Wk42PA=V&t'6T]G)8<d-brYh9%TJ<(I@E@;`1+6!X7@1IX.h_(hdA*,A173i_6mt8W#IFkha$9.^"S%9mm>m8=jI2_YKo@XS=TOTrNme!qL;tPPF^H_^[<KfoldY+mgj47?=tf]LdYtj%f;+D_p3[u.eYN:!T88d/33mmYJQfV@QKmJ]l1@-TToPWfpX0giAp@6U^3qDqf1=LC:EB8,u##<in>3@`:*b69E3ssFdi2!)OH^$ncoc_/Dd2\q_lM;78!)@TNeQD?e+?7G(`G/Mk'&[-e2fe(#E_b@%$M2<Qb^<+;eVI8TQ?"LJPaWmdEk^N0%)n=N_<<]-G2pIMlU/';jpei2YH,6BM#f2\oXQo(r*)]7GjEPqJR9WsWSpE'oYLQ[Zq5?J2`%6WjcjXHAVqpAd'XVjT5%0aLKZ0qO,GmA:hA^'<bb^Aflr!J>0,fNe6!Su?45T_7'OK*]^4nnZmk3_@:=;"c@'K$P,=[lh!cA3offFftPn&#>!s:-F]-%Lh,r/$$e#4_K1PJ9NTp0<UUYe%8)-h3rlCZSJG7RmQD6!r#<$uC4Db5`15XgXd@O9F[^G#L+af%uP&$SMk;;$CQE;;&%1Q78,,U7j4<EH94P4b0`+o0oBaJ1qB*XAo/3/'TDcK,W);nPdJGB%0V`7$5EtrPbokDlWQ"gb6Ip!GRmY&(=..9/(0goVKulL4qL,Ah_ROr1-8Xi<]U"'dILb2#">!P`F/UXTV\jO))bZ$UCpe)(Z<"4<40k4H456bjp5.EOjmTL:8@W]lu%dR.cVY)7_k7Hou7)C_TDa9pOW-NrG<@aTW6"e7fdfI\j]b^F>a5FmG06i<,.Do"M#24l@5DB1^Ek,)I)9GjaYYVQN$*:9R=E\(FZ9a#^U2\Ar\P6bL*K@c6IV$)]3Unr^Ij_9Bt4=f6YLEO=$&kB-hN,XbeOG-%mNH*d97J6`Wu#LDM\?9aA/?!_2#7.hZ:L\4fV>n&2I\qS-GRhJeOua)6`8-&U!0p\+)I&XIBMY7FZhHa:TBJJP(4Zn>R]bCH!)56<VdljdUcGp.*&ejZJ7_`U75RZ#eaAnq)?`(^c7C]Od%%o+!.uU]hMrUCmg<_(m3:(rW%dtK+RR=cI1CB-(02A"l1A<//JNrZfbQG-jK$Jb0chRhDkB9`p%RDD8Pt^N6OA51fsA&a4AHLm[@JZjTi#8Aec-D.H'h,-*>-%,<aL@T7_>-cK:-\LP<.6%>GOlHr<2#Ob9PnCp&u.TkNihom./fi^QKel+7E5.u"k,?;&SA(6#SdNiHFI/K5<._?dN5L2`if\Z&P[/+*oLlt-Y$5--o1NO#8DLU1MW,"$iD5kL#/:TYcrd6ON><Vc/S`)t>$;^NN^+9f*p#V[WlkBKhE'[)a^OL#Sn;F.j"b7BqNO'7-FhQU#U\nIrunIY6b-us=&=psehHQug^)(MHFWE&rU0]NdeE'h6%%:gm1C*+2,1eOe<+TjlKPS,retAZO@&eZ7i]sqL5CnH;9%[<ZGg/2WFbjD\b.[#3]d'L21;r</I6.\H5Bs1\u4T;C>K@<=Vo7HV3KTqFbMu,hp"G'iC4PK[pU*SC=]CHY[%8KMRh<:WtN:bQ5sWb\hq3/1rU3>eo"t>>;)([57n;p:7J1&aBsd4?"SIDLrIZpe[P.*Kfe>1\,r`/ru![k3AFLrZb\'Ou3'R)-f3as@Q!^tb2UZ.'kC.^1eKo=hE@c$l=BAdtU"2=Hn''")lSbRY>&/`%V9j?Kk<s?_mAFE2>+,W),!]W;\RBkR#&XOl.HZU">-I6jTcg9!9FC.Mtm!8<jEsR:](DO>*/Km$j`$/ESWrXMW_i1`P_I1;>!5)&O%StNH]#@)!+7WT,p=5`i3j`$OE5SQ)<qe''l,p(>0L\W>g.3]%V>Y'$.K#b58eqlcRe;M-B4GJVV8X0^tO3:l9fYh7%Jb8G940QjMZHFJ.Rh0_S@+-3AnHaQo.0lF!F\6b8eU7Bkp:<ACs!T/`#XH6H\V#(G+,[E/>\>g=-ZaRXT>&&!9(HA_N",/U\A=0>l@2VS3(tnlRF5dWA;*;)+S:J^-(=7)d+:C[foG0^!ceFIFD^7$%+cT&'Y&iu.LXBD^T`j,i$.eV=@a7_K+!;RT57Q?;N;b+"<8l_._&$jZc].!ue,9)95g5$m..F`$+GB6FCukbrYjJ.lLfmchb\`PU8`h99D.#Vb['WnmWXRM<N]l@82?=YsF+,i@<s!&=(3(`?3Gjo',p"Rjq,ma*+A.TOXk:4C/,#Tc(gnl:)C[kE8qM"J@NXB:\,X*`3h"#K#+h0fRuZA\[[l'A&;6?ZOGmT+<%!2WulecC&UPbgT^Lc'5Xt8]^W>#pl+iEcQSbD?pD>Uub:E%kH@,M6+%S!OY.X`7"8g5qZ!jo:-IJ6++i:Y:#(-nN!m!EQeRUnqaf*Oi^0:':A"qff=$H?DjW\@KW`'2?o'fA5@jrgD6Y_@M;/6nJ%\ml^*jX%QR&dE4rO$MT:t"l/iu6KddC+F(#n;T>[1*"fN$'Eo"Ol)!T@W!M\Xg:#P)4,a\a8eCWAQ,3J17sCbhDpUpc1Fp5"))K3bDPe^hBa^'O"5KXa5"K5W!I*$GHamS>MP=upQ1#blJ]NT\a\>2WPPlc>T3o^89VuHp*j[5%9>mc$K&<^I245(uJ8p^3W_#Vm"XJ1Ng1;c3[HM4LdH-(,Oa/bYJV_]M!aekZTGH2gK/A$r[$hY7DrFG!JF#N5WscZojM&?4u*3MTnaI[m>-Nj!a`+Mj.rAUA@:q%V$u$mcmS5e%qC]DpZ(0cF>=CYj5DL>Bnbak)Nd'G-_C2>6KGtKAek+7X)3==s.![T^64<\iQGa#&1._lHroFFihpCd8go2ojW,lga`s9)98X>[X(81*Q%8KHfeo&+,A],CuZO.RB-!d#K5?=kXX0L_!A5hpO8o1&DF:W7]2-(@sd-U^ilht7H*Jet%6QXuo)i_!->2;h;'Hm/[pI$&j4QnT3lj?@h\qlTn@Xp:na!6=6Ck;k$:?lIEZ6-aA+52@_en2@keO=r4eDbjr.EY2@V(1[:>4+T7\o$V8l..OH4:dku"+05Lo^rWc3l^"EebW=\U5;<sM1&WFu4ltE;Hup]j9Eks](5CM+#HUDM9J&>mh;!1,#'@u9trmXV2gnft=W8Q.0Lquce?>H,]P1j3GFm#gb!S$(e??H68;sl3=_fqa\AbIS83$%UsHWeJdBj!q')Y&6^,?(-(q!S#7X0*IT3tO5-`S0M"ncPd^2\/M3ORS\D`tm6):08g_bLBeG&T`T[Wn[>1f3unFjXNFr1YUT'Gt`.pX7:2@8(F\T$e\^)ndAsqL3QP;J@I'g_b@7&K!pH*6c:gN;4uU_NA]V`h7/P,:7'.?*Ss>7nTPG)AABT1g?;-$5)R:`JZuX"&(K)>-CJ0K'uJ.:b3pE"_tBO5.NM]n8bN-Ld`\*%OFmrHc$""&<=4CT,+sHKiHSi%bpP4/[(__P$k[fk[ug3;5WaMCsS-X:Yn,e!,!$uU1eW$Um:sL)%j-nM)D;Ct`:PWYR">O(,r@dJM*S1%lASTT/nbPJ6W_(KI34H^Pd!D.7\)uPAQEV/KI'D:Hr@6K^M%AEmtkIW\@11VN7f$;7_Pb"Rd6\Z8\o4#m6rd3:7of'X88r"#&t/nI);CR_a^Ai79eJY$f5.WsPc\!Hf;NToJb4&h[bqPs%qSD&kWHIAoV3gK"g/006XZ=`O8/M/>9[>d$08iiqi[f=D2@.\$,L"L%JhV^1Z_/X0ak44uX\oZlS&G`Z]>FIN\3_aSgW8fr0JCDkMTS'Kp5K(Fnl>+4/Ob`m!a"M<*#N"0DAd"mDfi-IgMWVHP@0L<o'\9Jr&hL`s_al^<Lmm&H]X.$&'LB6h+Pct1e]9m;N]d#:*+k#Jc05URIt;jf[-_l0]W0Ik2(gdD4P,GTX>-GY1?e>^Q5Wi>tu2p=3"M_H*(SZ;(t]rT+eV6&(kBDJCdI[PrJe)$.C#f?^i4R[9Y\Zi:s:(?^-;NKT33%s_%K!W#r%@ONFNJ-o(qO+Ic3[jRmeoIs2`iMau(?Y7hIf&qp+K)HmGKt!GVEE2EYS7&k5.J;)*1:"R1o&'`-4lf6;^Ar6J8,>_3#bOnE&L/$1'PHJL`N&"WZJ.ZKPEQT_l19(`683OHBG,+G?F:0;+@>jfY=/l:89cH+<i-)QQia?l*@V"E28*;,,*[E09k/:)n2%_4nWrJ9q"MaVQ$<ZHua>I%<R`Sr`@&ur<'GGE/ZEOSP-Dk*J&d:]L2>e7/-^0jKOl#+7@KJG:%8$:hY^+Mr4]+R-f0'/OdZ_63B^MM5KGHqa]EQH\=Ss_Z57WGC9lBlpPK^N++m'g.Anmq'UWOOC$_tl;V_,#]IBdBH1&,6dCNGb#"IS*f7Vs*=5*^ji@VPG3K6$(8O0W^Q<I6O@$MTN[r8o.q"#u9>Jl1s7QBuq:COm&`sJT7L;mueK&9^bW?6LZfSuc.EPq:hKc$4!ER_^*YPa[g[liU!A^+@F^l>H=^pD05/)imuDrE1a\#5ot0jPghb)EM&fa!-N!G4@g,Uq..#SnY8AITO]NV\r1F?=Ic.S0Pd93(ND'0HO?SDFm(W5ko"!pT[mj<!_*>\-u:C/i._3"HN_\5:k5tpiWp@oeaNUJ%#^)Dh73u3H/I+_Aktq%Bs-5nLOV?@U/RH3"`66cCP"I*]rC*lAe(odr5Bt:CkI^P#_+K#M'!H-0(!MAC0tXG7Qp3*tj'i[;PbpKN-%2R2M5O+gB=M`).ueDRo:0#3"XhO+F0$WDFnpl]s!TJdnCt6,o@Uo;j[qV\uO-=U-0e_CR*\:bXH&F"uqJqCFq$%28VVb(F]H^XJW"mI@O?@g(Dm5nE"JW/b%N#`*_#^)h>:`s^jHg/SnjPlE/Z_m$J`+lg8gA3`))T;_5jl5C/(9gLs?dVTMN`#$^s#:)<G-h(JDOU<.Hsst(i_/j#O=W<"NTLr[NGnm3/km8_\cc7*i2Ugdh&da3`0#W`3Cl:sK9tD:]I!q0N8,12M/E3GW$h$h@"f.0/se]KAHL3dB%2f!;M*#M?X)DYK@-CJ[T;n*CG&8t.;RlUtJ=RUX2_bCbb-iS1FGd3!]J6t9ej7nEVd%@2^K=c5hg_Od=Tdlf;5c/I`SjQ_urhbFsE.*-InhIaf2aHPn#rL@?90@cmTW/<]S5&oSVa)1#ZZLneDoLuK_/J6)idVk_@IF^sSN@/pS\^OXNQ-^[H>QKNTJGm^+nr.V/*+FP:\n&_7%k$2\q?`&q-Heq![lQMTYPLtoB&+GPu:^B&0^/Gm,jn)uoUFC/FA/B.9G%qb\nunTj^BP4:Qo<.SdLcS]oQ.JWC$$nb%*Y8Pd@&[Lu=&%&6HpM@:M<%&,ouO>6C4E.d+X6M8S;l.1O)1.@HJX.5h*KF9sT(c3ClEsX7HhB$JW+W?k3],;mAq1Fd#$=pGV%f-@T%L"Z2ab+!Xf$3r6@)>m@OtXbcdYpDGL,5nEoF$<iWaFlo#Y8nO3O9>o*X.j?9!;U&[D>9kG\6rJjFkCAnIX&fqYFkic'4-$5!#`K'L*,-dBG\1tsu4tUjtt<8(q]r+G5N)K?&Tb:?RV6$EG8V=eN4_GJr<!DD!l4CSNm\#YTKRh4WY6i0=,0%VLL4t34I+)aD(HiPL&/1e&R?50+LW]#ipO,20sVK_X`q]MgB==QULa6,bgX*8!j$5=F?Lu%HgTnT\>8[7T87Rep=,Jd@U7S6;N9=JmL[ZO8Fe!c7rpi];8SDifa^ZU)Ck;5Tm+OZ^&`plqlJ7@e.^-Pe>cos`b@c#E91E6l-0%m%Mj2t;[=g_uUd0886=G09W(^MC,u)24t*3,k_K:&5Hn.<te?nTAIt<W<]Lp%Wl95h*MJ9r#tKZ`R*ggK$.AltEG0F%^CGO]3%qW#lkNhU%h$j\OoYhkNtJO5*4?J<CX^&&n@.KE\J`5gJVr:_7[`EF]^G''9_g(uZ.NAjLEp7n+Sq)L5q7C+4$#X)3_a!6qG"dH5KfR*/Mf&N'1BU6+*2/LO.VT$d$fH-;AYg1Ga>34GDYLEKiO(kuJh9R<eMGg2d&F[%MtLHnrl_i@^GG\!YdW+*csi_h;?aF4rF$og\:Z%`5n4No;fTl._NO4RCCrf*IM]D_&=uT=Y$hRWkml=&#i",auE7X]J.V%!Z?HZqqVukBCqRDpXrhB@Q#)A+"f2W``l_ng)Tgb_g%RMU.>0(?a/(;`%$mA+<R:'<o;ur0o]1KmNXoha=h]L7YU[1!Doq>B)tkJ)8N#WgJ(ogD"s/gQ>]",R"L%kFjEcPG5!#RYmMU=*O-,iWig!jS*mf@c_O"1&uNJRo,6Fi$nkOEpl!Qd?%./Fr0G2d1W3lP0/Vo,ak>#'mG5\oO=O/(:un4rHg5%`'1=qG\i@Djl1:&($Jtaghd0E@c25aa#M`59e6p=?cePro)8r$*U'PD2Hdb`PS'AD"C*4W)$b^6$6Jt<t]d%jeSS?E#K)D"]I/@=^96T[7g*DT!!V<C/o2sr#e^(UBM3Bu]X:H`,8_g9F@IIfNp*Ah_je,6ib,0I%:L9i51382p(2q#1V=g_nkEoZLD\$pKg#ah823Nr=29)Nu,kEXXN'AuJd,<6s"h5ul0OEEueO!1qMh\H$u3ANR^3/Uf4IV`5ARu)>%ZtIB[(fV."9=^8oBU4R`AV;D&.;JNGf[4@-"b'q^e#$gm\ZMYY(Wf^@=Ed<p*o2)e)05b$isK,Y"RL?*o.i3+p.l)\8'aicQ5S1(EgolQ+P2]n/&cjGmHIJJmd>.XjO$[!\o#q1;'5^[=da4tq,D^)^4+n3Js'><9_.oOMH51SRR7)5i;O6dQ<D7Zo\0]D[PVdVgmpN,+7)66?NOatj8!`hNgfl3pJmO+a;G2*Yn)q^&]ACa[FX6=B/tOnuRd5OhY79p\/S,626b2pGh"*%2lr(%+N\hoEG8H_uDursipjBhQ_;&NS#,G7dt8#O/,A5kXS^-pS`NK4S4ULu]i#sST_OF=*:C%Ii##H70c3noGQn90N&ORJN;TCp0BF8!!aNtK1KnbP(VoU,oN!kj\I3=+p#E#+@79[ID6E"4\gq\!:1\VkZqR!sI9&IYPM_6:AA^#;ZK#M$LH!qrac]#rMTeAo25S&Rk?7OS!4DF>W7I'lZ$3"Ltp#tf#&V'A_>t];$CA$_".O7tGEb/!UCC;mV2u\OEbL>]L@S'+o[[8!+`3qdhJ^Cfo2RH=qdN@aq!FYKhfJ4&"QW)O.>O=adaNY!R[D@C6ke<-V,u((j$(\>;@f>%*fHJMj\$Y+P_<TJp8Kp)2M&:clqcQ5>JHFLaZ;d2C"2PTJSO$_DTOC$QZ_MbnmZI,iF`XTG3+h'HAe&DakG!3;EC"0<>4+poUfgjTj8UX[EF=sFhVo0](IYdiX`!n4Zo#q61_O805au]cQ&`%OQ1=+7-A3u`U04DN%J33r)/6`!rn;-/\I^cGet9]6E!n'qsOA:WNQSlP+G(HZWo+_t(eHH`#rhE&"OoAoaua%6UFPQZo4s1fhS0jdrUH?k9W@Bq`(qmVDG4OY(>]mb372uW,8TuG;:s?!OF]d'/q"moULKO\m4m7B&!d2ahc@H@b[+V<4X>t"*R'``fOD35e:3pOND$]ab38=@!]clU]mhH@u!Dj"#Spd)p842msZ>:*Z[e9\9rgtf+#HY$TT4l<MM=.u;ED-c58gAlf'k`7HM:i$E!f7H\3Q0ke_iIm#I2r'q!7;(c/34+p.5),AT']i%g'?gU;`29IB#l_+^,79\7ZrV%6kOkB7V3!XPNR(gIqLT3oG''CLO4P/=8#LbeCF7G[kD7Oju*#FS@d#;5g6ur80U=08c?6f=?J;NVAAs>[XdKNR]Zf(T?-3K0o#fZp0t/2,fJ)(^@R>&*dDD5m!AV&"bMZfc1S:GVDE[B7pAGHk>h(<qpDB,n*]/B'2K**A*[hK()!>fAI8Bd""U'$Lqc"f^FM"#rg*<I`nTK6e"!B.E7<M4JRI_-7^i[dOJR"+<0.nGN+K+6>aJ2+T:aLuc>@_57h0bEgP:G7[j[W9<XOU32ZRGP^DpU*\.b%98ZaN68`*cNWUUA@uC\ZMI(D+`NdR9egKQS$rO+.E$Tg;(s#'%h]N.Q>.MY/b/q,7J4=o>%RPhFkK0,]=pUK'D1Ze"1co!p;\k'0_a_bp/q5AMeM#t4BuHhs<*&N-uA7%=lW!m8JIh'/P1m5;,^%C3*PZ7n\@t-(/l.JWs&?tM1ud;t)PY3?k2Gj=CI6mXOoNOG=a-7)6!ZKc3G&'<M3Ta\n2'a^P+"o.tf<i'XC_!d8gH^JXA&[q]A\L-RtEJ<1%1q4I/YmfML\/@1tt@(mtVtr2t9*QRp_XJ2sJAM;uJgq".l$@"#-PUEns_kgUTD$+$iC<EjVKJda&Au_!V:I7.&Fhs#AqBfQB>r;LYg3:rFk*kdfF7ebSAIkXnNtm&s`?5MT7_SH"\hb8=[tK29JsuETG;$"nt1+turRG!jdkU#^g=r6'Y-51dO)cXRaC/"GIo>4rM&D(%`L4hY([iIiPa:Mpjm0WoSIof9Sm1J.Kl%4K"jd&kB]pfYnD"73<e\6nT6ZhuCK)+"^Ei4rAE@8An9F^:NtJ`S;qoT2QH[V"dMZ(YFc[Gl8)`FAl[F4Oc'cd9f5K_CQBFF.h03qe,pW=r/%1^,]09eW!t^_D)(*eXOF(dpi1=MkCDqV-k;eI+T4(Wt)#45r+_+41VYX#Xh@!%em&2(D8<CJ<3b/I@4G=#`aTkgFVF(6#UK0@AId<m7mdZE:`@R,rksslN4rG_).:'9dhB+/._)1cAos3+T3#X+UqO0Roo'^pj?JG\%F:MpM\(W)U7RNo-_E-oTL?&p&'om-*f"KgH'71A5#"gIK<?q3s-"_rH7$\!A<cIp/HM^5\b#2Gs:>K"0#U\(4:\ha`/^`@^SE/N3M;W2.*>BIQ/=(-8cLk2b(q>pRVp](hP8>'#+D`>tSb<T9K-b@&JG8F[.=ic"8MJ9ZYfCgH.N4Q?/Q=Coj)'IOc/i464Kl:jP/1O+h['[`[C+Zku289dKGh49`Xk%>i0hWmK)g,MIAp^V]:#+WWM4>ekE<5?7X]A>f9F)?.sQg_Z4j`d:C('L&%<7g(#^]qRlAK06]=5)@2qZcGeL3_Pmc73U(rh5@kq_3f9k(j+Z^L!,i;j=$P_n+!1S7ee$BP,V[jV6LD(cMZ'XGJU"^KZ\P19=0uS*gD4<dpI4W"s6e\i9kt[Z_`_^TF`qe`!;:Rm&HsTej**TC'ds8C2asJG*f&lWAd!s68HA"=Cgei>VA'7;3.BdV>.435cd\`m_cd_q=I6!1=#>f+>iW__AEcsm:38,4mfd2N@1aGT5]rklkU@WRh2ZKNb%oe1-Ugl<(^c;%Thn=Z2!MNC-I4(VuIu4_sej&t,DCCjqD=SmYfU"cZf?C_UAcH$(f6unAs?g"Zd;M'`(W:Sq\+Yi<3<Z,Or3F4d(U+EX<$,Ia[/Ug<d.aW;$9\mR1@h0pi'H\bu%]P1$sjLfhn_D+g1iQnj\=7"f8OPS4M_sae.AR>W[ucr&DJq5cA.ONt-`-EoMG'@ZuP)Y;u]j_sQr"fVHRo_rG4G)9W,!Prij"pnQGaSi\&Q"+m(utI&IFJUb@*U/W895gXlV4&\Lfdjmq^!Ne2Ku`]@3PAs!QHbu:m,tm&@9b]!r:+.;iZOqgBtG`W$2m-`op'I2&77f25LmY=,1W\iOpVSA)9\Y@Kb=C,+O)%IZR\"c!3p7s>Ll[k(@G5Mh9a/E)8.[b;NK@F&<GeJR-+#K$u2n2%$jE-bKE`Z->H[VC5''684<5U^\ePpqYt@+Du3G%\l0=ug[YnX/Lqc4^2dc)bIMo8uE-1*RQ6Vt02l&r9cn%,99BQr;I=&l]B-]Ge6M0**A/ltj+`^8e'^'P^3b.t89?G2JIOVJmFeCU;$9d'D'Q?G,PQ^s([<l)m2"X[f%J4#-+e6p1?ApY#5MaIp>Sa[(@31_;A8I\<TD5F^u1ldMd,ZA.orfB\SiA+ZSFLTfLYgAUQ7Dsu$KnOUh<?)m8k!bIg^d<!G,uZfJ3#0UZ^Dk(5/FZ9-H-Z;/Crd]]D2kZMdQHajf#A#;Z\h+?.9f"aIZAaDm'eU,5HGg=<Sgi(r.dT$$qSm+b(i,,q3[a4!0>raq/=/,MnIsRG5G>K4N/X+L0?+1p!ZU&g@T"c5O(6Mud#`+.r>oFG4\tt0-_QjUg<Ljf<-S(8;j/"$Jj7AjH3j.#:/)*huA.%0UI=##(kaKA"c96ZVCVN#PE$]]X8i:m#unt.pJV2;MT"R7_Ut2n\=,7L!.3cd52h<JsT[R(+)T^m=GtY8ZlT@,X`aNi._5SrDC..SA.:Ykm^:E<ScWR:Mg1S6LAO_a<ipAW36o&3)!cule<B'.Gomb_EThpZ*i(@&3"/062hMe>_3MF`8k)&9NCRr'&O+hG3/"-oPI*S*jPg[a;hJ5Wpjegh@c9HdWBVN-OOUb^o4f72VWq6a@?=KiOR@q>Ae43+Ws=iJcBK3?mb`%2<*$1#2Z`$1"-1>e=!$'r%h1H;mDqu"Tb"4k@PTT!(LApM!ma>./h&oSj`a:+6*5q-/\qi;Kj^dMSk%A0fH$o6jtj?qg+]mS]#QJ<o#4*64g`?rb"CO!);540AQO+,)cQ.kkUSeXZ(Sg<D9VSr](_Sqj0\Vl675H;gUTh@N9;,SH'%EH@5N?kLo)sf9$\Gn@n52[o5qFr[uJY*AFLC4R$WU`khCtlMk`O);T=Y']G,H!qm&jmp5-4.o8iO-A>ch`!P0JBe3<skUW+07B,q2+Y4>Aim/p[0_Z[=M(&IaS>7]quE\A/gO^qoX&uVPiI04hdi]*D="=`9XM66uD\;>Wn,.qJ/Pk!8Mu*f=cq:Vbi0/nq#4$MI*SCu3>/4r%B=C$1M_^IXKT!p!$NCn#G/V4528?W]KnNGUa#&,7[<9HbUAApJ]p,F5$L8aRg_ZO(lO1CL'B953&<:F\o;qN__!`e$12Y1QXtpB$\8NoS[1>m9p!&DG<[[l@a4*Qju#P!7!Jp++o0pTaR7fNQ3Qe`8>cn@.)t5(5[]Zl`J8!i18l5XO$$">M-+nlB7Qmh_R6@L'&\EpeGDaEVVFs:RgrSNXh`c^bR9j9to:'D`k)g(BW>!;&_+u"N0kdWhTkQjYVjA<uY;j2tN#ZArJ+;4<:q;8-O6SZ5!bLFj<.?PNn]24-;juX*E*19"M.jIgN\s4Q"J@&+^tI'UXB&31f619H>DK&4TES&=e:,ArB/q(!&a4558\4&`[SBR,+X/MsZu.W[*q:]lVGmd(splm'1b8$cD?R=/mJ+82G+k@!8'e0E"<LdiIBLqW1(IZu^)aV<m;/=oqn#]LtDdimGSo<h.%CSs2kW(bU62=7*>(*-fn[Qu/"0I2KXQ(]K=W)'L^[$=9mV#u?4c4-aFFie"EnHZFP8kF?.F,Ijm+foM2gr_kRUP98\qgBnG^q8sk&^,R7!D][1r[3CKoW$dMqo)@1Omk6X1C?P:[^1tJpSg!+-,o0B$8cL!)'.8,)E\/-_>WpY6JHg`#@>J4%AJ6fM6h?2W_rrKZ9n6Pj/M</1e]%;9k()"dRCN-Sg_gatoo%c)G>NT-(toT@cHa4=Zj/)HAru^!;i743,CB+?Z'[(I!ojtUl_`P_D[7$"0LhC3kG>XeP0%F,=F$BYTphie#j%"0Heu^H<)DKq[H#Kn"/sM^]f5pq1,7!Q"h1"]8@o/=S$Cha9>H99;O_\=N0fZN;k"L]FIPMSHEDijWK'li,FR`aXUDT*W*5_iSB63?L1K9phaCu4C,ReT'lInefMfZTjcV@OtKP5<$6\lJk,Y#cMM@G^kI?6i1MD"9][$;44K/^9.dgbJbjH^V9jXB(\o+Rm9eA4D<8_X=)C/Fs9^!d7_e1+_ua!E[c(RXja@2=;p`YfPU/A$ZMNdh0:1d,`]lmpSZ&[l$XN;:LoKf3ooqf-Wa_p67_Y!N1.'tk4X!B"IPRT5uu$C=^Fu,Mc;r1hW5'Loa0atGg&VSVGWR/=s7>4rX[4RbMS>RO%gL7p_2\FkS+=I[DQeH8kQW_sRSI:M2L(4/f9ht3/<J8;_k$!fFb?0ns)<3UZ(+YlZmWu\j%08#H6mj.J,HoYXk55jb$8rlrCG8q:Gki3+Whs%=gq[RR0;"m,8VKAu)__]LNOt:EjNc?Xd9W/d0Ad#,o%cTZRu)^=iT$#N*:I\&cJ$<*M^`)>bP&piEDf]s4<gq\9R"T*CVOA^nOJNsl8^4),A3&;o:a7>)5B/%N^q5[_>,sMf?_4S5t1`YXH:$0/IX'V<,j\>jYG.&BQ/$/:O"f7Z!&h:Uh'Aul%b'<u&<J@0jjQ9H!h)"F/;)bgIB[Kt=?'/p\F_kIQQsCPYT`r<9)d20dTtT7s5CP4N@bL:^4QR;;eh'[7;9gZd':H$%t1`tbtV4:%3(+RM-"h8t!$lK=nL#9^Ara^Np[VbpDe0OBi\$*.1uP1=lB"FhD#=)SP,Z^?<&lle@CWDK(<L!(Ulp;*QrA07_s`Xs9BOHMH6KR1i(<X_g/2kgFP,hT@g6t:Vf\pVR_BP(-.=6*QfWQ+^QiXb(GQ"gj]4iS1b@T[V#7X'Nc`A%,/OJU9oUR7"O6PJ(jgAO^LR:pL`gisN>`"%+1AMVRQOnj;u(rCL4Y@;Q><Su\a#U/qe>#po`+Ec-aDI7q**AqRe4KG+kV^Jtbqk()QEJnG:sK4XabG>LCYg]Cd+HZqpp7'*arkE6WY!eKjn@fpb<H<5P*B2FU9Pjo<8`Y\LCXK9NF0mU81(rCo6FEg>$u@r28G=XPI^LMG,L<aeb!i>Mm^[12hl(6TDNqF5*Qm[P0WY!nblXqWT&$Z0J_&%UURA\+8psEYn't/G2hP/inbTrF;)DqAV)O$-u]"_g<J7q@bLd-NNKgo!\'TS>Kg"h,Qp)EKZAeYOVJHZ9uR=NPW64-\VT#%,f4>EhBBN8M^7cR4=M=P8#PK;9co[-55!7c!q<bWcVA#$uf,_"3@Wdt*9eZ6sMP$0TEHa/k"6XuI3+'1BF48ad9,4kC^]lr2j;:7oemBDlgQ0(.@-#C-fR)#>]G?GM.IEF@S(;tM6I71QHEUrOaualFrN"LE;.]iV)#9Q.@;8-ArHS6h$Xll6q7AaWrd`'!'*0IF)lm;;SS)\]Y7+_2dMfM6IiBK#YRLB+N-ZcUscaTpM@))O7$tokH.RrYu$1lI>"?oRN7;"!#11KW8([5g"gNf9m,46r7o3Wt"\P%l+Lq<c:hR5WR*"7"[Ie1gKJ"]#[)N=K'A&8u5d-r"[SH\h9-Dn6nW;_sN%MN-2QT'f[.S\4Vjjr;p32%Xl(WZCk1b)IiA_eWBh,olFP;<cTg'UMe.EfC+$H+]$dom\jJ&e>]4HU6Wr]D$G8[qqdVKO<(-p2BbnKuCX6IWu6A\01cg&rFd)3W)q8N:eXmd\U+_YY#K)<5Drm?Drb:B8mQHk/&HJp8YXRDu'P<[N_9%3o>P2mCsste*aJ`"DtH#jWhtHi'/]RY![U;.IoC0c.bU+,@a*gVVW801SpnJf'J9fTL[O^@CuV;:\agh>`I4kV.q.N:-J0`^\*<%BjI/>X;R->Chm0^Q<^&=,#t;l%/D$@[ae(r=R0AK)b(OSid\9Q'"%Dim6@s&UKXAV:'YZKCWqSN>9Al5*\3t[n,SU(s,&/r/q-5>4)uq!7?k1OZsqJ0h1+;]hk`XSkm)Y_ceO@C@'TdU5XVm+_ut7D$].QWPKF2!j\eZ0g.O6VjG3/_5UPJqNf:;l^7>VJAf`paMM%)0lt`p))9SHlUkHctssS?DG2Wgb[T7@]2ul<]m[qGUPop8E*+.@V@1ja7FqqYMLc+U\gs;;un&HQtNiFriq=;kd<M=pIfue.)OJ)D^sWBD-n$&5m,U@7:mQ"IJT1l\OWOD)>Q$-ZAs4$GQu'M4C:L>t5XP+rJ*I4S(a58\.J+$=VYP,o/OLa4\[Af0X)DHDMkS9J`ZYWbc5&MRT->kfHE*m/cjDUoAW(sRgO*gJ^RE<iW5;KCcq@h6N)&"35-QaI<RcWZ_r,C7/>L-/FOk'cul@7Z0*BW>NtU1^(2k@pms,dmo.9Q)V/$<kPLYZ;4G]k@4WlRebm)l@W.1O>hE@37_c)"#uHCO$iW*Gg4'q0B/=#^9;B/SQ&Q/P*im]<dBhhhRqm%$@Rh%ae>2(Sth]Y&&M"X.PBcA)(/s=P/Qf#8&T\e=Kh!,HO3djA[AhZda;e!0d(cQREpf:ZG>S(1l,BZ&&;C7<9>ZDhd8'%a`n#iLB8O*(1/KS?c;h/^!jeA1Ka^`J+EP::a*NPE%"r(<:[h2pGW9WK>E*Hmj]s0<aiJXj:#1:2>a3/JITs6U:3n"7]&cc?_<\o?$T/bpA*;<pga`.1Bf'Hf@:KhfK(6(2Kj0#TB^]B>meVN+p*_hpA0:pQYd--g"S8Z*kbX@_fIA;t(pr*uZb;<neaZuWqo^G$Ri'%sD`N\j+K-&R#I5t!0#an:hQ9'UD#R2+-Im`>BmZf=I[0hJHHWE.XK-MZI(1p.mX4#6,BM)as)_CIjma%T>,L71XZVqi*Th6/<8rlQ_c4ETY=rRo/=ntZ8)"eUWgr3HKFZH=43m"ci/E,V^8:o0gRh6_C1T3NM%+Kh%5&Wt`J/So/s]r<Qb?rtugE^tI<fpfKKb-'*OW;9[7GZR,u*O[[7]PQ&a=CfNmF6P"6',t.7UsttteD)lK?[dBp/83Y`+#IW4M=0h=7.je<_([O1Y6/456[5Q_M?K3g4`oXc;Tk?eqkSYJVR:495<?W-1[A*+i0*1X7Q^_N/a.`54O0IbY$uM]H$W?DM[t,[u#0mm+crh6@KL+h:4*qKLq(bt((YY5F2@i".eX?tp@HcrKK\;$ju:-PAYnG/mCnZ@1kgt&C49LRS%Gafq^^KNKbV*=<lMb@]mF6OJ^r'5_/;*VJ8\_7)%5!MV3>p\2h&2>n!+s;JhJntu,Z<m#?VFH9;4-(s?]%\2<=:19@3r5@7Hn<=>k7'"mK2"<-dR!5p,J.>,/`_oDZ/gP/;CF!h\50Gp$0F*K:"S)_U:;BR(I_gj!-[2fP1j+3()qo7_@];nI+Uje1n[G8>EB-#35ULRte)QXQVW-@4qf`N\3^6J\b+s>kXn-&QHPK[gS*`Z,[L0\iXEqE.J3PHs$p-%P!N=*!610B9W).<"j/N[KUXq6=D7F^IuLrIQ4;bY!cA\EkFncmHqIr&=!95ScR[tekMQ94<DciB38.?3s9H6!rlG<;_3!a^G#DpXIP(Dd%HDh?uYRiLgBH&+<fTJ#baZ5l"U"%I8K+&F!(=#s`cWFh:f,Hd(e"qXe5<"*NPdSDO@ho?2->M_J^jVU6*eQ2s#.hb8Ia_QqorsY9ZgIo/%@$M/c0--np-*GV+(a'.erMgsNH(/)C#VS0,)%4d0';Pm3`RL@%*l7FgR>Rs=m^K,N']d]=Ht;rUB]dn0SlntGHcGLsV8!gc%k7F6&pV#61Mq28rt0^oT[\r4U.GRO3+XQ^";UD\9alh0J"Q3MeCc.:$+RBKqcRYUk"C'p[-#K!UtiRhCDS:U/;1rk%j%\ljc%2.1lU<`+u_=dn21h(4\_C-Ld;s)/?`NpW?V&u;$U!4&js6gX7n-m-?GR#%.M;*##?n)85hTZL77cr-C+>5r%kL4RrCaKrG#F0'lKBq-RTee_HnrS<L+lXKH&WY*L'k&+&K'_dkRb6k]hdPDI?0b9FtT^J!ZfE&:RMV@=t=f*kT,PRZ;EnqAnn=Hf\QS=<otQW\gPA'4q:9J!E!><1)S(k0sD)))+Nc!dHKPd>-ejeI!CC;tK:2Q$QUY(>(3[\'MuN^Cf@YX;V\;u[h@oG!:HmVC_EPQ*ENJfbbec5uI>^GrC`Wg4>;r0*-&ZX.INSecP>iK44]=t.pn6/!4bS"A;c^h[6T86=r`>)f1r'"YW<l:Nt;#%;=;(.X@P1^bT7u,mrAP`AU1QC$q0<Q*hI]"$ki4]=BXFZCeIp0f9FbrfA-roCVuaLu]5jo@Eg8+1l'71EgS/]81I;a\2JVBBI--1:atqI!)<+bGjIN/H-uM,\&%*sWgTaLLa.rtrQ(;n7-;*t_kPBbD\lt_FNqC$rHS7=\FT:;5.Qjl[<#Z(.)"obE'b0DS3f3B&J(rZOC5YkoNsob^aGYA=MpQ)nO0=tiqi[s_rn5eBB+'U++7&6fM(k*$_2%=5==G;DTI#='aIL\=odV5R03-XD4h=0hBn)J\;8s0ct!UUAm7=a?gB#q+>o79ilRd&:(+Wh8j;?BL,o1;Sari;Rc_f%hrF+Q"hVH2qHtu%\Ei>6[>ieNWd!nuc+V?H.\0apFG,_;7Fiq3hrg5s=K3Ens(2F`k)d%-oh$JA%N]]0:':bg9InI+0>T.DcB)lM$BWV6V$n!4c'rg'XBZ+3GeZK&;i6@KjFc\T"`D9oT*_c-c;Iet]gh!nQ8iVMi6X@@[gmP*7OkOJIh5JrU_Uld$iCmJaO[9rso#21p44u52^4(#8ldE+J-C:*Z#f0G?2Hl"jTc5O2&gYggH(.PE9'"($e+/L[C%H1He[5]f)1+b>$$/:RN-g<Rlh_VX2'Oo+(2LE7)XiQEu@d;0dqNWbi3X8QERU.<9'RrKPSBPqO/i4K;T6nKeIC0uEp)]>>`N"YoOU3bu5S]=<im;cK;Y"[Y%<H<98bjtnI_8^0+k(0@,WB2oHVbV<Wmj!L<^4#>D*g'.u,Q?mlJ,t<GaF53h"8?=k\(+kaWWRVje]U\4KX/*HX_MMg;BUIY`;&=f94)?YPZum_(`M?%p:*6VTa6h>dDK;LYP1/U*]S(YY,MMkl$4KjS;&1:1-_6AOF6K)G.#^+o<#ptQ;6Q>%pmWhSP#AWY233m&=9gB-C:Gb#X6st6Vnb>X_Ags($S;*uCAiuFh&17uIJM5SUe`buh:18GB)f&Rh3[ePdhkK!G*fsm[:>0#!]=9C_ZCm&jX)+m,EDj]H\mR!e?I/>k.@7oiBbX\b4kblZp;DI$?+cGlA@:*"`<2j>C+^XU.).pV78q`d*<!]!6?OR`U['$K]<]`W4d<g2&j7j0B/%F1[8T"[)U]cM+buuLr_FDk%j>rtsF"=1_5RL,=kXFl8c&rKLWjo3,!UFI=+h["g>pd:7\AIuB@FqiMOtfl6c$7C:k\Kp+>DgQq`Z?__9tTBP7!o@_?*;51$3_tSm('7Bin11Sth,nfb&9B>lsnm/Fh.Cmmp0[fbq`_%&CqS@?eofJ-?f)%k>lV,`\Ug1P'S38-?lbeVi1LGs]*]kDtl6_q?Gc=a4NC"TN&=<_=/[r5aLNZ4=NKMgG\>#Yc/uP*DD1,Q%bpOqo]`$^[lgC=R4+;l6JtO//hZJcrX;KcWWERbY]%R;b)V;1?US8g7S6@(rt]EY.$J@7E\H,e?l$6T_QCB*!Dh`3IoHk6ItKe0tYd7Dbd696<V.#l37K1\BX"e1bs1_T$<Fla6Qql'<ND^5j.[<9HnSlO=5j=D:k:FK#4ZVZE:80k=8tlD4AdWpaZ/@Z<2W`c4(9l@NeS,W*);%D2rqOLSs.dP.>52W4>-?S''[@BZ'nh0W3iuAP,lfC!M3"#G\'%1Z?p2ABfN0GbBJm'#6ptm#(A=1IXW[nTu3JI"8EXQ7W&(7@@t`hPq(Eq$-NTca+7GGtadjW?(57\ojq^:BQ>TY&4h,uhT]grFOL'0hWVJU&B+8dA!9c/nMG`oR%a57$-Emo-*G<i;B5!PVQfBeib]r[;2EI0S>RoA(`;e!<SMI,ei*"1B[!@/!K*2Ds@K`*bMS:`d%bM(=.Ei5B[`6^@`$Wp6tZm;CkfAT1)7`[u*/"V=GC*9:jZe3Jj0;"JM]O:t6k6$lYl/gQ/3i-kP>[aHPgpH=6B3G2q*7H97C,`qrP-8N+"\uesH4s6[-8;9S'4SN&)=(0eP#D[<FJdj_/Ki5icsA>91rK8a\<XjE+N]f&>r^m8O]pkHaZH/5lpZj$&s[L4qC<o#s3DuDis@P&oD0bnS85\cS5qsICejP+^Mr,oq+uAh\q9%j9B#BR)nO.1N#r__7f3`ECjkGP<.Omb\[1[[h[=oPIH;9s>5ZSM*g[hG;"g[.PAlFjm7P5T)-/In=>I+-L%StX>68Xi%O7h:qnXll4%$#,nX"qeo4,L?5-C&5*MGtpnL6>SI,7"#r['DMC``8i",u_iJIg;Kkt_Ec0m,4BOkD-bK"g#$eEDT@B/!c!U,tkgKK"5o,nQ0#4s`UQ]06<mW%MfH<Iu>/BKt`7(=V)0X4"1+S"r\Okf]V8,[/+u7CK5qpGm6j=R'1e=+El_V>`H/7&<P20[8NqPUIn%+lePl>d(adoCr(12oe-3I=Xndb!/`STHr4'612bOn-=D@^A9tgMPd)hjn9Dkd'/,AiUmNTNGdAX2oSt5lCm<ir[c@#S37P)fRF$eg;m`bCLa6-eV@!X$7uc]J]5nFOY'&Kh72koCflBgg'lV!K'OjoE\JDaNo]/umo8<G$k3j`iZEcGH(PaepAg<cVH;PG#7Z",(jM[&K"Wip%[U"FC"(,5Lk%YWQ@A&27r(!R4A?QdC5BY]@HZ(4[5PMgd2Rs@0.jRQtCt>7H0E>>:>G@ddf$5r6*65WBiSEQ5/8m#,W:6!\GG'dEWcTIN7L"P::0Sd,WsX84:_,jstY._jc;`QGLQ5hWOLFfJ#d0":@5)nZ9,)O,uod3q%&*tUi;`6.JX8dR29$D0lSf[Q>]h'd2iJ28H7P@r-_"QauY`(V]=D_^=;(%[0k;/NT!j9dBS_@hk@61]q-3cN?qi+;I1>aHNXOJco#F^bf/QUq5IL7lUkN$P()s:^tktq$qWNfj,o1%Kj0[$Mj]-&D!!RlO$HUU^6E^#`Z)_+n<pPhSn6=g1*X:YZN*dBnDdH\_!hYt62KgfVu19X\q&Yt+JP_T7\!*uB:jO0o%0D(FntTpmkAU^9.Y+OBV6;HCl!1u<H:e>9ILEnff:KsPI\HXTY=+[\42EZ+)P9,P^GY/dbHRHb8I$YlQItZ@-+-,4#6#7>`/.X5&#`6o?+J@9uqTHH%C`\k"GG0_nG59Z@el`t8jpgl973oN*askOrZB&_;k)4ODB`qP,lS'S?#O-+_q_&#dMDP^,dAL3Wp"G\-2<@SQ7XXGrW[UAHWg^)YM'AcV"Z=i')<6-M8(bBXAkO'P/mm[a!$dBr@eQ6isa&`;kjudL;Rjf@N'ScGe8X-)KG_33)ADlQ9mkA)`91#IDfHg<R9o\0QY65=V?o!n%>+=KK@G_R+ppfc%'1srO5t:<-1;W@_!`K\)U[g:tF^m0XHS"ZEu@R\JsO88kF!jl,+XBhRgXR3Yd8FdYPc29Ngq90NC2JiH@8C"4qB(G5#c^6dL+4J_QL@FKa1,A8j%m2bG'JVJr;E*tBiTM8gbr*S#RpZWudC.1V,1$`uTg:j%=L8.W)i82QN*TJ?mZ\i9npGg-69p&Ze`iEY'd>N'JWFPX/DBU]FT\)AWP`A->'e3k-((273@A9Gf.eJ?YU'AbcX*G"<<d3;A'NN=bLI#dQ0R5tT6?Ge&LX]q<D`s$u'lh&\=mG.SdT8:Khu(U,LCOu!WsKM4clmXk<<PBhm%Jf]^>6_!pc]XI[h4.CFf(bV<Xf\NM],7HA9'8*A@0f"[k^]o]!Y,_cF6.>qU=u3`Y4Malk%Hd%5-P4H69=36YS!*F5kNjR(4A@J?iO9a)q;Sk+W.44HERr[(V72q_+@)OJ7KL9a=R?O<\T04f=#:E'd?X20+a-F,@*9O_j/IiOi<LUa(B_/%-@*GI2-l,T.f49NB%U>C=S4A-hHJ-Dd[mILZ;7uo;VqNDt(L9,%e01R9,tFS%J-CORA:#1$l^j/6Pk0\QX?=@l"ho/>V1-HZrF/A&eAlSJ"l]F3r<=:0;VJ1hTCg7oEVN1cZ;\*Lf=TiE"PQPkm*2_i+keja?#m6X(j..3D*\[+-i>GWF%/09A^kTT,*,$F=O4AYqAUX/_%F6WF&mMZk`h-uHYu/a'ZS'E\#n0[4Vp\Hunm2V7nr9A2SLadhr(JsiJ^)+ipVLLbU2.b2@VgrPg6#7EHf$cYHN=C_koVc!-MIm'i'.!W]0E+E?XRZn_Wth0)qDQL`$BpI(ZSO*6O*<XufciN:pg;2Z(/o2?5md1uWdmPedG;@I#]MBFj68?TQaZ@SC('.67"7DOF9k<(V+T[/@%0n8uHUJ@kIC7[TN_uFPa/V75pT[NP5a/`<s\$BbALgKMEWbZNR2r4kUlq2CB#2?eCDnkbod*1cgE6&f8Moj_jN#6D#ml.Ht#])cf$#&W5KU%K+.ns'ASWKT2-"o(N3YQOUZPr$HDn!FjSY#5`G+VeJ+=buFm.iU`JYNO(W_fu?$tkq2N\7p0AR[an[XY;`AjO9,@k[b$"_u%_[YQ'OZ3TlkA0D+fJQ?b09O=N+CE92<O?j(;:?jR%e1!]4&O!2.%'(2t;!31.X_0Ka@DBbWr/rOK.EZlaYj%!_rMK]EQ_G=ahoW"+JK:DptXl=a5nsGY"ugcei[:+t0r:TK?F`!pA=n#$Pn/LlD*5`?k($3GqL:kM9Y`aQU(,853OhTG_ri+\FfKIW<;l+4O%ot';fG+DL>CMN14:"\%D2'[>kmg+U5`gh'J)1dNG;$m9Mola<,L,ACcnl@5Yu+l"LqDZ`F]1e2H!0]_c8``W@;Bt^3X&OY5IXZla%f-;r$7u5!4V%b4]*$tW%MTC-Ilf)iuc:)'R'X;k".JrET"i^4O`J")GB#nfPZdAHt&lM?Wt^jIF;\"'0A\qma.qb^3!>\0]-3\hRJu8!(mNI^6n.p&6E4cBC:'*:$6G-303Lj+TX`m-KCNKkb(+'"B5-4]qNF=*mr+lba+U(#r;SA8#c3F#f7cL001qjM6&HV#nNV1:EDcH']=aW1QZ,=2lNU]L4ZEplrVgn=tVVmp@lMbgQ"3E>UtfCO!9FY,cW]Qmn&FU`)XOa>=o"#:*D-W#@ab*?J3U[+OU9s.pffD`k\;=5CAWff37;Q$W%UqtHu;^ZHXILf"9NY=V0dFTQ-A2IJB8;gGeDQi'2=6t^W%dXEidqk:6@NYS.BH%'<uhWR.DNJpEPCl'VX(nTQWHf@hbB*(FaVEbHPmDi9*YOD&!jB,nm+@(j(['"0Js#Ena";<:]^QrQ(_E'ZK:a`!oH=M1HbtdGhZ^S9WN6GP2,UW]a2f+]0/ndUh-Y&B/U#\,rd<h;P"tetl1:]TPrR[4YRb!eXf)5R\P?"HKX4?<UkS)=!#X^^K.0Il[prTQX4Q"_dLo)\]4*8PKI#OSJ^qdog?Q#[eQl-^lnM5!7%GZ="h=8MU1q!Jo2$;#!3)CRiJhckPi6Yh>d6F+uk[uI?5HWV<=QP>HK,0U?-kQ]t>fo*_r;"KU>`LFX<,#I"q^8S"p#o$-$k7-N/sqZ3;TO[^^occeM2*'G!2BGF[<lTXlA#dDNC=rR^uPLgY'HXFDGtB%mG$2R'pjL#X6C>4SapTWZ/55Vd_OjC-1%1@mJP7dg/!<%Mg>bN89G^q0iqP]MVVaGJIIhscej`s-ZKR1ddV=%ag3Q^t/Ch'$;+(9p[+aFmtB$s"oTN?#SL.OS?NK4l0h%KI]OkAW%YJ':U'[dO/''h>&M5B9@uE+hf[n>@8TloE7Ah15GkRL4#YhW2an-S)Ic]7dnf@_r:sQSTs=N"us9X6B`1>J@`B(t>.A.Aa2c7]'41/94@l<U&6oS@2N-6;kSt/,ZdgZ4&/@$]LqBSpZqJ7n[&$8PL""!;!I_93Di"!:$8Kg8#0ul-SBBD($4h4R(?5bib%-B$9(eq/a3s06C4nK9.'Bu*Z_ot`^pDJ+EE\5P1R*uo<>CmQ":QtAoQ#O`uW%/BVor;W1%jC..aLu$!^hl=^ufeOA&;UXZ_7+e#Y4p5*WW`Ah]tZL/$i5%cIL(FJ<k(3!K8-'W/BOOOVMc2@`[c3LBX3u@hVHjd/9#P@/Tjr_GG0!9M20IFaL(.4spCadcN>=q/^H=5d%[9K-1/]q&kgmA,*;?*(!U<6kLIjth2Clp^4f2qb<(aeimd0IPj1j6A/TlB\S:FZ/UbC7V&IfHpC@I8kd9fCc9*/f3"_htkk*Qcj._["9cLXt2_U=d4lKiYF]A.B.(9)`Qssr/iSo5@CYIk'ef/VMNK.5aOgAfGJd)i87N&\2>\aLqL!"X%ZXB73i+)jdLFC`:%+$Y@0cu^qD<);n6'.kDp\GZ!A.:&EM_1U;D,jrt1m@!5mEV"ADdSU-@pIWHA6O"^Q\o8p@;d%8USiu++>+"Cj2N\6V;ac6!#RGV<)Q+_[Y&AIPa>Mm#@g4sqe76Y`7^.QJi,Tl9NZ!#_iF?RSI0`-TY$1mr_fSnra`^F;?LZ*eYf3E;A:r&/_HOHr9r!d=^l<u+YgemAU`t.M6LW#E1Q\Wo_c?AudeHdp<M`KEsbuU8:'$(Ga5n?"$)L<uJRuOnM*Cq+D_#&*n6hR$"s/@b.:Q#3TQiVG,oUV?JdmO0g^\@ZA:*Hb'%l`OqNSmE=`1e$dpGi=m"A!IM*rW!6SOl#eu#@<XSaYL':aH0I]Hc-fR:06Cp3kUuNqeb8Oc>,UTt,Ar0Rk<m(1VNRHUOI:EFI.;r8Jk;[7X<KB-6WIik'gZj9`^C_9k/T+?eMR`75Crll!'W!La:3kYMsp2K+X>\\=:j)qBC;.)WR@:S"a>tCQ7X5jL"-3:@AHa@jefZ;sWB[XSu&Fi=f$BN\NC*d\N8JMA'Xd<Vpm1JC%HWIg2+kT=<$O4((#`>2QKEdAo-HLGfnotoR<#g@.A2C%>(*p\:[[^3HkC^QPt4E"L?49B!g\U#Dl6I!s0.iDoaC.bWtrCJZ33sc<\#7l`c:u-HbZ+lE*rqr3.fR\s<E1mCPDCPHq+g/'!^e=UKmi43ccuC"ntu;";O/5c0BWJ._\`iN$"rSsYg*tPaL[-</MLq4^J?It3fnK\ENE%W%,pFs@B+?YtC?j^,o%T3B7mjpQKfG9ReSXhi=Q8\]4(WfG]&Bd@og-IEe0s'eU1@a5;ihRhr31!l7:On&63r5JX7.]S(#]>ks]&n9qOf*oJ#399uOQA>Q?LJej9'mcBGYA95Mfi>^h`pL'Qe?P[cgk,,AJ86>G&LoQg>Nk2`I'.(h9r=ZUWM:K$]1@os=ie&I+_:k]Rq*PXMbu#iF`Eo+;!N34D>jIX$&>$X]`'MWYqgThG+1F_7BN(4b;sUW2fI&Afd1H#0Wa!`2&%j`;^5dJE_80u(p:#<3?knRmH"0d&_"3">R+e#r#@=/3^pmi(/=OoAD"aMJ(IC_;nI\re"6K3<d'/_p_B2m#MQV[KD!n<_,d#43>`mrn3'5;!@k(^6rA]-&mg)PZ*dE1D=l)!-uP.@lM7ks$:ucgSZt2PZk6@WG0cgDuGoVnkkHN(;Y^2R-JrP4tFD7slm&EV[9nZb7:k-4B+g,j*$$eK!=[^`Of<l<3N\amAZg"8n@6il^*I/E\khSi<o>V-8+/dmMHoLX?.+\aqIP(R@)Ff^X@M:iuH(#E_?%\i$iI`GB]jCA(@*I&r8QZ"_9qn@(6ML]-qcI-A69m#O2]\Vbu5N0,hG=CS7BjTrc`p`,ADl+4AeM(+SRq+hVo%Ln\nGha]dT:>%D5(Fj[NalU/n-VL=m@*ba[VAqS:YiTDd_D4lA:@oL`]JTH]1iAd^;m'hq0qd&&bG5S\5L`;iOQ^1EkH$CAES,M#Jjbq@RJ514?O.I`rPMfU3IB2CB%fZ-/=<'Sa#PM.-2Tu%T%DOjbB)C"92YG-`l;uj`TDR':@&Z<giGmV/[t,BHW[A!kQ`p_dlSq'OTGONsD=@^D\[n/#eNSW=W"SJ809uL_,rq'`.hKSUOUPl3'YW`&lm:O4muQ[Ci&JW?.SY.Sn5ZU2pAQdk9(q\?r@+B0b[`"Il1;J-^PB:4U0epr)Hm\/Du(C%>"#iV:5#"l%g.DQURfin5bKe)DrDEjT;^[apo4f@0+$q@=gW<_T`qT+kC/NhdA%>,##eParU4,F]M@&+AD,^c<sA^g6iD63Xp741CBbm6.WRW-`%RIm"O^;J**V-a6HNeJ.k^>%-.Vk&T<K%B%fD#k'T'3.C>/PME9(1j9p)rU'PSVhbNs,jTcs4;@@e"UK,J0Un?t1H1SF-Z,TM9fCEKiH#S'UV:[<]dH2U:+7s3]2.tUC`7h"ZUp*M`cc;^i89gH/;Ft;`O<`U`)"u&6IROFc_HMZunqE*2_m:A+7RBI3*\t@(F6.JRO*mdG5=>[nnW52JF'%oco@1*hB%b?.#Z\Y7`1!HA@9,,CK++aB*!AL0HUnLCB$bu9K=L*>5-%+ebpEp06FK/&d__^_d\FE`SAYB$^(shHIo1"L:GsBe#T7_fKD]&,FR:^(K(PLhk^8H:1?0cDL-qW-[fT-h.4`IIDO>p,h>ll*i]]!C^%Y$7C$#J9ZB9\`6*!Wa*nl2'mq,C:ZoYr&Q=$>b[g=)>aO1u.knnVR5D_E(gOVr0ssti6Lq=<V75fM-$kcPU`998+-qM;!s(*F>pao0GUS"-O;0#jK+Ej_WGT`6,lO<HJJX+02Z[Q:MUQJh08g^0_K_bd>CIU@(eae[Ih+s^PVLt\h'T.E)Rk1,uilk*+5dh%5Jo?t2CXp11j(eY2XVrKopU9!l^%sbf.):d;kZ((jN2s3E`SRhR3mMd@X:u[fS"?M)O*P?(ls@\[.L-1OUKV\6P_h&g=9(YKlWOck0lUY1iODLZ[['&"u-J,!n9'nN8)!'*LVmKl/#9)mguXi]954F"a-_:,jb@H*I?uX\8@.H#g(LUZ7lhct^mTTifI'Y`/4_qH/ipLsuB<K!fIY&;?@WRfS2jq0WkhG0eVb.-*XfVHmmsQg"FsF`'7C!5%3GqH4s_kE'?j<K,cAG@R%&/XaE)S/tRGa":?8O6nC.9cM&Nb7sidY])e6ZOK>)7$UcO->MbK2dcA"+Ljq?rMAO7AX-&_bhW3V1ABK>T9bW*SQ5V7IfJm?GE#*.H206\^n8S5DaKs,fu_dmHMnG/JhidW[aTl#,lUTnYfm?)I/Om&B5%XnrD2LAqd%'Ot3"D[Yad-JI(>C6+:#XC!^R)@=9Y)CC[kA.7N,X3i@cVl&BL>S;UDD%JJgp`Fk]T?i)baY)EI!]a.$G'b-+3bqt=28*+:"PMA*6!rB<6rL3&PDT"10?D*tN(i="VlFO)H`?cLg(mui0s4]WkbcnS56;W`;:`7R^0#dVPKiU.l.Tl9_91E6@CDcuU_=r7)e%RD<X?S]d[%e.ad>4f!C>q_a7phQP=@0a87gU]ma_:]MM%%ltrK$iVSkC\.0J8gC0L#8Gbkf<E+aPb;@\m,`n='"GYn]38&I+Su7W326GZ1Y)M>'T,..X(.8NF3Z5-`okD_,1Oi'Q,nFXV%8^X_#&e!,%_>%_]u+XO4#?'o->H>c<YS]#=]5?Od8\SPrdTB1kQ[n,Pt("][GVWMm\8jsMZF].NWbFSVThpWo08TNH=DT3?"\sXls)1:(mZk6d9X8HV6]j*K8OYDYoY^1D4.[9cIN9m`j9R>COALI7ka,PA$t%[k@9G3Cq&lT?=DF!'@l+XU]NpZNu+U7tm36[^G#NhNFfrKk'.gCcl`i#T'IAt/h(15D/KgjVsZC6M=RI1%2HTntW*=/0?Ujtuj'S%61c?M%1G/I0S)@E\4/=OQK#SZ['Kj2S1COC-7_[9gRKJFZ*@\-8q04So]5-Gems;-;Gm"a1<SW9HjZ`fOc61[H\5[(i.I:$)EomRArd)+PsXIL<]^L<B[?"DbAhYXbOANQXqQ09I?9(kUrjY^q;'KLKtNm;$b>U7W4!*`+/N&;7s?rA<6mg3M$gA'^fr0_4<aVE?T:2P#ro*i"]I^IZd*$`@!4RA)ThQ$oc>-b1P!6V[A,tQR7cYQ3U.QMnaqIDMF)]c_PLr1],TXukf/F(J>#*=9oB%9b&])S-rh7o&X847>-Z]lrPBEitZj?@:0Enun$aZIRt$?4tES3GH==<t42^Q/&93$8OJ56L_HoSBLQsA$,,oTiX,Xg#"^ro7Zqs)dk5.J+EpS_u%dTnN1Qc!nrg%d^N!<pteOSbnN:8a(Gg\3k*V_;KIJLZ"FpKEo%TO$P:Se^@Y<#oH6cEe`-hNscfr%j]Z,qe=#<%clFI1B4B)Eu!S_%mtP(GkO-GoT%3poQk[To]%ckO*1<00%GnFUSutMNOT?ou6_N\7(."[&S/=kIhX0COcASpgMC_Yu4W-8(S`uZm^WCm<5NSf=+$d)4X3I8`Ieg$L)D\d!a"mbpQ^,@.k+L4A@9a,p.BQha\ec@uS4BWFE/(r/3o=GX:3!EqeP#"cKVs\-99EmVC54Mrh`mGk2K$@&F:8;sJDs7@I.-gVIsU/%S;aXU8%AAm]61Qsgp.E.!V=^3\jLDBPqfL,(8u5L>_N?k((4EoFVmpes)f=]JBH9O$_3OZpEF4J1u0Bg=g.T0jVb)CiFRPBW![SGV/b[fqQg`1qm<+>P[??Dka$##TAjW?28RC+oDgUMlNT.so8/2#?QL/g2<NcY7lpXR,ONKgN34/"70!D,Y87\[-tFga5&4!r--oC]d/tP\9Z$rrK+`FX3j"h*/3i2.NmV!%M1;,2RDS8<b@@#lNbN8QWWI?p9nn@4>A5U;:Ja^nu_r:49XO]t0E2Hq\Hal)./]>7MC^KSI9PN86tIOS^:6p>I5)'j"gcla\_Gb;-[Mm4=-QRh"8D/BZp*'-6gY]dM^o_eFl$`,@1=_1lRlQ129LaRYKlZ)TUZX8:q+4Bdlk`3r2*@!aA'C8;e7M^XraE9b=Zgc[DCVc[,\Lj:c\E.T/(mg;Z!r'>C*k:^W6ltpUYTG=hX(_6+FQ$1C:?3E\h*E%qG=o&PqsD-[6?Q4tJ&7$*>A_?j:qg>NF]me.Tt%>3^.kcthuk$:pk&tje&5V]Y,l\LM*HNlZ2mXJ<"YB-.CG!7[&qnRT[VN+5Hl?6iu`(HEAGUigWehZXUc4!:C1T,Zd82Ht7i,b+:dA$s5T6"NVn)B+t9V!4@]Nd](U%]:U]OHa8_O9)`g.)6I(+@U0OL+3ms"a%t!KAhDf\V559o=ErGZuGcOuQu^$rDTdf=St]2X#I"71FK,6eobNA/,TU3&GbR1!GA!YbNScQ8_kPTYGa"JUGTQc^5Gua+(H.+a8UNqA)YjR<e$C<Xd1;"D.bKCEt+U&&(4VWmVM(dR]/^]=D,<\e&1:K`>D.+^]KY?sW1ddj%,tN^!S]4"AMB)69YrgQ&Y9R%=_MK_,1;G7Z2F[Md/Pd&&ZJpq0=6*9)+,%q2M@lu:/_YoDi)BS.5*Xo0;!u[*)b2?(XTE/<`bEp_O"!4-H;EmF/W(#<6PaSE1QBL;7O<R/\M2oh-X-0;N62fp$=@7kJ&<F9EOS*5Vt?joV,Pg'mtdM0?XR/^)rdH,B`6Un_"sU7`^Deq?bsJD!0o9L"!*(X6ec\UeXI^lj_qufW/R'63c<p6+s,.\-Dmh&IJ`%;c7c4iXO3k=_u+pgq0M>I^UK0'kCq^De.OF5.BbP.qau@A],CAkkG^>%n<j*Z`s9CH[7WLOq%Ad^q0TJt/1>1hk,uG[tF)MaSQ_%g<nfJl\5eQJRCdVe'L&r3U8[SH&P&Kdb<UL3r':4WuSOVsg#5?OkQ:(1ElWTt]Zmho:DSZHP.eU0.m2Eu8<([n:<<ALqt$^d6kB#i%2f1;$P5ik]n_dc6TRPh@[oE43@A-ElqoQd58:R[CYZ@R@1cO/CJ4="NCpY<e"i.iZ#-[!W#BZ_DK"WE*MbPZWfo)T"th1)/MIn=UJS?oHTSc<rV!@%3t)K0JklQI.$u?>TW_g1Ve`7;;e43jN%6iC"hc)Ziod<"aQ7RU`B@)f:eq.UfQp^p7U=QR:b-9jqKNV*or6\$oNp?mbcid;bArR+S2^#_@M7@]FLbST!F2Sc@)sWnq?E:QUVfc*ThK.8Nd6fu"AsJQ@%:"*ib]b!h((XSXApX)[r2-pPU=@tq%8M4m:[j=-EWLg#8`')*#%tP[)4S@gl;uU^.)/(.82G;pX7lE"\6qV5(unOAhC:6JdP4.;E@,a+)*nA`PZT.i1Ai\Y-;ZM%^H/\]@HgrG?:f9cXQHUuS,*/NuSA0)<q76:-P1J)dE*eM<Ubca7skc5fl*H/Vm2L:$W!STEh?@/4A-jP%-6r.DZ"RXR]B>YV(UqN6&q1a8OU//'(O9m\E9@$TrHdfNBbR#Bp'/l<7g0!c.Lc0KI)>&kHlC@0/>V^_eT$,,Mo\m@6C\C)(Y((+`H[TtCNdl9Y+UYKQMM2&A,ut(\M"ZSM5;G]^T)8R9ofQYOoislkif&jrr1&0_1QdCe4quJ=Ip8g@c!-9)naOf>K:#KWoR*A^pHJtL0e"7qqkd1S_gE4Nq2]S-.b5]&L7hr911E_2L7US;!]eGbc8flN4Q_@$W_PPhq;u`sMN>5sB6ps?-:!uFK<65s=f6_qdUiof$UX=gfM^;H?gu6>_KTqGkJVkisn4ULfnG0ptC>YmcNOXB,/4e&e:#uX=DG&qc"%]>_R8f)j4T-'/^n#6N%Q/S*)!g>00'Fi^_$Gr\o(ju\!U*N=<G_\H@kKq0gntb-UXF3<Q/r3Hp18fi-UC8\9>nG$jH8ij<?A(&Vj<#UBK5"F2L1V.9%&OD$^laZc#[PU7`<:YI#k$2HC11pRR,>]c,Q0a[2g=[N\LGuV;b#S^gOm42<O&3pSu<ZSD;S<P0TB2nR'A^=XB-6\*"YD`l(1d%O!n$Rh.;>][!-SNiK^dU5ce("ile?Bh'GRol`!sp:p=.TFUT*F#I3g+BVUnIl.tEKjI:'\a<].r*_Q5KT'DK^Tl`M&h8Dh+`,c,IcT2>7DNtr5_u7Ru2Aq1Ve@*#_B@J.+P(hGuF'T!U-9W!]k61WQJGZQu[rPqHgu'un-!X=*3]k?sg@TdjVkT8/6K2NKL<(I".Y2m$M#G(tgKRJ53!%Bb!0,5S^.iuA'/Fd:Z'%qP(I6r*s$,g,LZ,;+b-`!">6X@IW\jt22sjDG*u"bFZf,).<sbE%H<W4gSb^1kR[8T:)OWgT?E2QDspQ$'B!4%CD,\=Q_SOk=P.P<f#iVhX^Qb\kEj>ea?K1@ZGA0#P/3$/(6'-K2N&D$A+W)k'?.eUR!A+:X!gm0dd-J`08U:A1Rmmd+DepuUY[%*"+#O(Phk-:g0=9#i]?mFa9J&_)Gug14*l:Q)SP;;_E@$KjmToE=70]g[jj[aKJFJGk4qp;[m]Xt&D>^g5R$l2`k(9/<bU[tI'$iXS>tN"%Lq=WTQOI+U0fI*`DfjaDXtVK=&>7G13Wf&m^Bs?Z8+=]$'$pD3>ki=qbK-O6uYD]g_[N_T,KMTcD9Tjr^>gpSiQhk4e1]S;,Q.#d="'inO2r.D-[_Q-m%6*4J!9_c8:&nd*h5\:Dt/:be]U=HiV2f_XGgW,M9@mP*LZh[o\1Y1]TasplWPJkc<oTZ4kVY)_e0B:)H<Ff7]fs-3r-8)@SXpK?pU\_YfE&s:jH-;g:dR6(IL@_fN%RX*r2VlM+bR'O(Z21l=,nX:Gj9/'brt0*WI>rM>QFSsCNX>jf.k1tD4+_tb6Z&+2)o,\7)('4lgW7P1os,3KHj6]D-0+;GjB5?dIdWqZuVFM#4@^O*@O,k7R=RKC+]GaC'E,Vdnd;4k7J!sgDG,u#agIeNfEJAqNF8l)#QlfqQ<]Xh?A`(:-/b;41FpIq"pnl`.-NqcFkc3n9FOFr7_.VbeL]@"9*#[qA@Gj--3em""^OO"pU']]taQB3X(uHiBm&"_Q<29eYe%gMA*FH?8]Ut'k^V+/.q!kC@S5#1hs!:bB0HR(VX<n?*N6Vc44&De/kua*FIHK2s_$S24$6pcfnFo(rK9jCmaK0eqSAJZEBNS@rD#G'hRN,VNKe]%#"<E)0=n'6+a`&&)W]m%u?e:!#mjdS040*uq[c5GXTNg_U;3PBRZ3?ie,)^@:Q*^S%>TJlY:^S>Q?qsA-uCOAOB<LpO!:;G(4FLHjelHm`X%=+Ygs.cpeeLf+_lnO"UpERs^'D-'@@@GYi;YVQkt#Ei>@CV>n]0Q8\G^Q1dgN$U!N#2&^ID3X#3cpTd'XAPSc-t>IN#fP_Z7R3\#W[tenfbjN:fo,hl/!_?;Z^W-@!\(k6?c"%Kq$d^!tY'$GZ0WVA6ER_JKWWe3F+AC#.2UGg$IaK=[O8QB=.g]-K[I=CW;HoK_eNaJ091YOMi!ae:SHQ(h5[<[a]5I%ba8?H)Cf[mFV4nLI+M$eDq<C^([UKJ6OR\Qp`/&W[=9j:LI+>PK:oq`HX,D%U?nPHJJgq7QbqIU!]^l-ODmfQ,<JCU+NFuDpf(;FX9Z_e,e@[G5tGsI?'1<rh5GIgt5+j9!hc"]F1@qg&e>]UE;"_^C%MgROU6[;N`?-WqdE(_YLN@XZ#0VCdYj]JCFb4"W>f^#B<B<LRQrH(qnut/g=/6]'&9_,uXfb0t<!m17dm;qEL^+aO-ojm!)=Ce>QOIm"OPMOOa"LaY7t-ml7EA!J_D3q!1c]cM-L.Aje=MSY/n_BQ]UObJ,N6R;:%38`SLGBsu%?n+fesg(Yk]#-4&gM1Rp%$!L#ZLUiBk"u[$%[#O>H4+t5^j6nQSZ<iR\>D"$E`O;q=ZW8;er[7nt3_E;.g%]pb8'_K5H8[!:Lss:3>'ds]b@/Wt^F!P&^i-Cn-`9X,o*ENd4</uWFg&3s7JSFN-KOtl'(X)t_\`1l$-3jnC)g5Pc[t>9K9#G:53nlR"L)@BV$O)X(%apYL)@U\\KYT4b&qHq[pd8H"'NaVFX3\setE!TWPdP,LFX`e)rIOY%7[agLnZc^.pnQjPTN7l1#?Po$>M$6-0.]Ql0'JmMURVX"]k`T[2A*XUh*#=c8BAER0[E)IIT<b19*ms4i/13rj)\`m$mDc^ieRe"V1$@E\'jIQlFsI055*%milscU)AnXk,3,3OL5^ik'non'\0/iT]!gA7&O3?kSDGQdb5K.>uFlOAO.kOqXH6TFqVW88M"0q9VfsEk?.*i,:'DO2b6MPm4:P$Xh=sYLN4[H>Y';pgHZ_TTHe[SE_SOd5Ruq7>uJ_9j,Sp"joqE8!0`n4m0u,=[d@H$7j+,Ni_sBnKtRTl+\@KP]=WT6h<")\%o]Vu.3+AfrREs?R#A/G3]UC:iKcb\5*7`HCOfi^XT4)3l&^0<lL&G8@3/%NdF(&`.s]uG]P2Os0N=$!Ht#:QOP:UcAhXYQu1.M,<I+?*(,j6W(IUtPlHdi*L_;5aK]!aUZ@?Cs4jl!'r)K4KA;EUD=]2'pkF"i"n4uo'`%o6,hZk)SL14O4Rg><BfI=A3-$]CHLm``J4RUdU]p).3j:7fc@)B:f-j7Ft/=m`FHbI[Rm3S$`bgr*IO@;dDgp?KnOVFdpIU=Lk`JE^Yud=DM&%&43.[SoW7(qXncqr+0j-^V,NN;1mTAlgr)H:?fE<$NM95@U?N0so2RVB`S&gar_n!UKe\gmG=i^.+^5M$TX2'+BaCM<JMQS*+$OfA]3+4uNk#YfX6D7&8__iruff.Kd\A^bBARSTYThTZ&]D_)Bk;,YN6/V"As<tFKIF5K[^#&(tEmALl\;2)_%2kIiZafC(<!(dBU@Z=`f@t,42R[p=&WC``.224.B$f4RLGabrSka(rS,SR;BU7ir-OZ"O!8>Y!48a_tKur?RA`.aDX)1;2!jJ2'_1]DC9u<k4kH,TZ0:S/;iA>(4EQd,A&=%E]&e,eB'kiq*Q.*6B>@>V)^@(pFkc;k]0blPQRJ)B`^'1l<p9#E+#!Lm[en5[KO)L,BQ+55B%XFunp$2WlL[inuHuQ$WYQ<s.1u7j?Pbq[B`NfVsj:e]Imoc$XiX'O&A_r\&d8O46Rq%c;b"\Q6^#^6$7"uG`3oNg'emN5A?tdU_h[@i9-=NAV=K>8u%9VBRC&,6-1b7(5*tXn$EEd!59/>I\m8Y]1gd)OaJaX8+_bhqQ94bB@p(=^qa!Z1ctUa$bp'@`Sdr'\3?6[>+A@(Z#b_QOmheh9@^5jRbRo7BfWq]I^)V]GA;RO_HX%\&F+O>P6c`hq3=&[.XQq/IK%LF--c-K3*QXj7%)4Cq21-SpZ7H\NePisHh4\c+%_L<hnR.:J9c#QuX_=u?lV)-:Y/h_88q\A.a+2]2/^GH(U]BUk+iaBGA[Qkb4Yhb%5)\Jm/N,chGk8SW"2EOPd*WJ#t6!'g'ohY]ssDL"QKN_:+gO?*sJe^eZT'l\]/RO=)!&6PceO$tKZ,>[VPa6($btYN*I>AHuA)U#Ep7HfS*j=-)aERToH^LQ2cS/#d[C_tdXU^XXV.F;/4Xnj'8NBl[=,2J)m1Gb=sp&$EAk625g&Jdm8qDNQp'paqWpf"Bt4`,B[LO8VDRoHF7=`?<Q:!YKd3_Q5NmW<g3\7=uj6.tB\J!7e8eN9:i<sqkerZBc[>3?q7!`nFh@:l!W<8AL$`W5iQPH>e7A1*i,U:H&!GR6+;>mHM/X56(t3=4<ZR]J\4&1a>E4^*;l#.d3+0jUlc@&Sj=a`XIOd.uiTb:k:2^bt8uf*:#84Lp-:IrrLI_]p)61Q!S'T41?g6P9?s6K\0Y#\r@E=;#(P@&Ni4GMts\$)t539H-e$B1eaVCsXjF0;Zc,'%I,L:_02Q9>Xs!e;!53"qpF$N1sb&T$^.So%(;*BEO@PgGMI9>_?%:S+lFj*uC(h9$,Y[%`tS:U6!L>(fUaGM6>D22$OA%8r=^S6&/mY\5MF*li&Eid9iYkA`U"5mk,B/8I'CPoCq#^7.t$<P#(6FE4\c"p;<'@).ab2T`-#_:/J1;[Rg@H^0`YJpC)9Nm)qAF2pn<SD^tFjeqZL[OVYK/$^ul7)'e>[W1`[n&M6.r74.].R%\']L1P1_t`Q&RQMa%dW?f\ar:i$6K;594^>+H@e77MD!rVO1/DUNj!s6I4kl'H)`HeOC=[!dLNd,2?<4F7LWT,L_JD=^s_YM2P"GMX^T%O%KAr]>\W+P@K'GuiX6R_6.b5KEF^!Nc9T!d*cDV'K4%bh"<LTXqn4d^tN#N`h9%RSd0ELR[r4?[eN/gq_iOPhd*Q;c/)B3'PhIk]gp<=)UK94sF*F4J7Med-G5;V*`Le$a79>7t<Ih9n?qd4q5.SLLVfeIu7?7;quSG;+[3nM]X`"G>U7U'Uh<2LPSQXM=^("BLua:/Se@@8Ym4Ts0qB_=`qce!$0pj8,).DEmnY7O6HOcId;7;-khO]?P=`22g1A/c0G(_.X[NR+bIF&-Y!BIRsi5SuK+mkdaNl_Kii6=7G]t2/GH^)+lC7+S/'#.gH<oeR]40I$KqGhT;)u/MFp'R_Z`)t([ZPmJ5M@ff3B=Ocj.e><)TD6l2oM/Fa5FJaY7lc41+Z6K60!coLu`-A,N-1>6Zuk2EkhQ(33p2BY;+&r(49*YXsE`mA$&]<XZqZuDLU1V6>%!UScmZL/3$:UL=AkME0a_!d>:CX[*iFE."_9c4X&Jf#CAr']_:fJHW:NHBsqAM<itHsaTFKd-JPEg>:iFt?L^A9I.+#!]*pGZiO0b0rKk:3gS*W.H)tH<e:r%&'3)MJ>3-cQK-R)`>rdW.QdL-L8:Et#JIC5D6W5o5lj#8u8_*Etrii`oD'3]=0]M'us$LnMFE)ctkhi,-ZF'G3+gZ]RdaQ2d1!Y_8'2N9lOGLd!7*Hr>ldAXJ$ULf-X*#:S^;?5>0u_0/ejJUNB0/*0cp*(XaUeeMn[]>ht4Hud'%R_Ip6t)K8LMeBSTbtj/fI)cU]t'</2Cb1du3PUCV-chpMqV3B8)>gKGEk%QP>)"dKf*p7o<0.&(9o!2FP9O(BPpstAdbrT$#:2inCg?"j&jbaLXe\.?A*J'$'JJ7i\Tb_C[Gmu:CHK^cmGJ#6FHQ>E=%"@1C>eXVgu;\l$XAI+JL>HgcR=8]BD->QJ&"Z0W=mB<Y$)mG\X8]HMnBW?MURWmt6:!W4)B*PID4Fg!\@g8))-&mC;><"/=?kdd*i%:s'97Beb]]rVeFB"nMXk/1.1P"5e]A-3n=H(NF\GK,rt@22W.<bBBotusPQ6:$SomZE14\q=P67>M^L:2_M0elX(>5,?C<ZkHqC4M53Q":CWV*;h]A8d1dVXTF+o*'EZP#ah*+\k0B$UjSr57U6ZhS7L,>ejH&Zj[ckIm;+maN,dNXdW?>ShgS5DrU$*$gcA0b!-YSZ;P]<sBCo0MB?N`$&/Sa9g(oD#JmT$F.M;:]lt;E8F@ui>o[.L6DPHkQ5.>%@,"^FH]7=CNYt'\5NY\C"fQff_9[Sp3gD\4.sf["]S38'm&rh;4NTWJW,ZNA7)+:,JO@Y7]bXt)#JkIf(iJA[X3RA*fF$0H@8h1_[3-.*N[:,MO0rd]`knuo%_h'dRnaVJ\g6,&:Y8!b^Ko=Rfp6heU5o;<sK'lQEFOtd.`I`@!^=MSI*Jmca]*'>01j8ti^.2-Pf1BCej(IZ,<ASFIfcOS3oAZ5YMp3Z39X_JqQG^.1*]"92%P8UNJ_;O<b&q(M(U)5YgqX'%aXH+*QL:@T1l$jg`ICE454tu6.sGX`^rSuFXLZLe0iVJ)D7HKZ!"ZAn0Jut.14lLku&3LEV%"2gZnO=l2ra`KHL@-pt@P;45RoGdd07!:gPW+21BKHp<uh2>.Ln[Pi/fI[4a\JrrK?i%fLnJ-F\6W!cXT+^-:%^[\mC8@&XYZj>H%'u#G^$?_$4C1g3HmuDXc'.gVBlP-"u0Balr(c5Mrd0``gFHCem9j-8"M<VT`aA'Z?_5]8T526Q[iibstdMK,B7ck\nXY>eEWj*-s;:?:kmMaTN)r6BY1h<QZ'VsV%Da^lNa+lk+MSo3'gq#s^A^QcR`ZD6fPNG/4\pn/acB[p<kjc1K\V.lO>4JQ^VoYm$]5h45&7p$YNS^iNe_5Tfjr,VBe@)<m6r/*]U>8E`5BOiHP3Ti?f_QLmC)*n[t[[7)#/mUW-#G(>["lrCZ>;ZT7GZ^Bp*BCdj)cO]ApZE):R,2@=#^afD^@BoadUP(a+!*[M1AZk2:afn\[qMWMWoj\Cm*O:62(D'oF*fp`B-Du<.JI\>qFS66@d&7h'9s@-+=s-O%._8E!o85-t*2>i<55">/0JIHJZ_^Xs.)D_Rjd?W,_N3;.Y:-"g:S$Atltd/?@YX<-EEra4fgma.S_oe#T^K<,lnm8'p'%'f,qRbYq]AV@QVP\rH6?[\:WnK-A%g%nl:X$eM!O[8T"eC74n-Z[[J?7jSaVg6b:Q=&NaXB_N62]3^C7(S_CsIO^FE':5EH9"R<n%72?s4G&-DAeQp_$e(#XXlH:dPf:W+t"#6B57A4dLOZ1ko]&2EWBZrU_aN]b([C(N;@?\CG,n\&7[(NpcG3sLJ=:uq).*<XGu:3Afnmlk-hY'FOd;j:tu(8b[drYe<n(t&Qq;u":-8u`V"C@%3.U1YDPb^tZgfo.%mDd]+G;PuL1BA'^XIX.GW[n_".sdrV'#e\E\>;NuhfR0rBDL07R#Ds>,+cLF45)\)sN4m++WiZ:P]L\9qD/q8,[P@qg\V0u1TebLaW6TZk91-X,n*:fKhfN1'I9)$0;'UnDa5ibbdHqXdXAJk6LC6BS6c0"f\gX]Po?jb#K'(@qNn<Cl\c2:l7$+<6e'?c1,AlZ'"P4\3X.`R"tGJAm@`^jcf%^&->8s@'JD_n=2?U2<`Omku%RTq!h/Uj7*'A]@\KF@joeR#D=XPJ*80HJRe'5p4h3m^ZfD4\?baQGjoZGtMRCMt5$2N&l>De)oUlNX9,D5-a"tPBEEhF:U[O8ekc``ih=@-QXXeh$Q67[J\OWsNK;agJf<Q\fjhXoEY4:]6W\r<tWIsP6([Qs3I'8*&FdV4)Ots"qdouB1<ELFE;6_LglAUG9-p+uN\)'p`hp7(*J;IXJ>AMJMQ:+R"Lpm%V_mJ"qoZ$^3Eb8O8,Hp:#(R'h'&G!1V23qErpM'M-KT9*<"gPpcN1^()No$9;]&@ii-MH]3J1+R,nW4L%BX4U]"17S-9?K@Z"7EndP@L/EhVsbSL#_hNU4i&$3'_J7CWuXSBpK<]!oF'T\i9&CVM)L+2:uQQU1UAe9CfYk9[^NSs'r8J^6ERdsh3g]Ckk^fV]Noupl'/r'+:4g\OAS3a42l]_/RV>eO7Fe?ZYe:sEVo\;,+$nn.(&)R/aN_qi+nn_sM[jaqOMML06pmQV7q%h8ol7W5E?SA[c.d+<G\Bb-L_C`AOgMBaL$e`3%Jk3.e[N;5e(#g7shqW0t>%X-Z1k9DJ:>Zc<(*`JpX5H0)(%G&$1'f%@!%G)/X/%Hfd\'-;)BCBc]SU>Q7t"m-25`^7%sKcgUfVf`+GLS5,VR*B/%F*<89kpkn3;Qt@AsbH<qqFs\CcB^;#jFAWA1FfNrb1jI*S]Ep\8GXYq@Begib^l6roBPB$Y+@L@G-P3-PC$^C/LlO"H>R2Ge&%E^)FjVb^\%P2C),q-&+uNIO30a(Fr;4_;Lp#_E'2X%e\eYaH%227DajeNu2WJA#Do/HAoKbruG;/N/7lp*]q%4_S%URb8A;P]AQ:^2Eq7m,qe-=V64@F6B$Y/f2%RhLF^.\\t8].o"#3(*)>..'7A,F<*&KK$?9EPQru?;;"4IdHM1]8qL/OR.cb?BA:,=VkFF+8=Pa9eF)YKCII_ZA]\Y#b],7k4aXVVUO0Uj/!G]?")bcg?H25P@Xi!a\qE;UTJ*WSoXHGd"1b/de['s0]'+En8+?O+aqt59P$-sP:`^oQ.8[Q2W//g_SI3b63^)]i[4X`RarZ&k>T_P4A@T8LGZD,187_,2Bn+LNqp=tj)Z:NDH-@shT@p$:?_X=_&rL8f5bd#/+Id7+$E^'hA5VV^Je-jY_K"9D(juX#Nm!>fKMt`Qic"047<Gs?'THj*QtXti"k*qs_q<Ut<r7E/91^2>JT$E5:HM#S0S>M#^!&1k6<>,(eA"IDYZWm6YD+m<EQWgQ-<p7/-gG-W2[r-Ru@_4+XA3=\R,9-0Xf0bn`4N%0?O1p],cT$HAZ@el8988CM00Z9WWfjl%Q15'X<;bP&BY7.kqK3S_oa=Elr1pq$MeV^G+*[#XU2bblJFcd88VW.m]F@uRr>D7PdJ*:G:3B;93$a3duos4m-j&0\*+PWH`\_cc@jJ_,DdRWA=IcdWK]lW_4*((JpbVEc;7)LHX%:ZnmB$XQWpcCf(d9[HTLh^GeJZ/na#lk@X\W1&JMbiKk;+h\!D+WRHC23$k%#8jk48>6%$>0SIKXGdR2'O.,[qG50?[E"meu!'&i'.aG's"NCkRA;JGi8qOlB2ih</?>KJKGIbm<`>_EC^;8W=4j;1,\EMu/WQ]jVAL,64c65/9gWD$PoqamYCTd+`dB5PHAM2cT]@"FXe<KP=)GJ0)uUAa=`(198s**Bi./nWO\aoq=gWk8FVttN6B75g&XEB0$tuNrViU-l$RkWF_s$XV8_9.s07f%1U?X!0o.0)YRQ@W9ILA<]>fht9,:%RoD/Qt0\Njp@sqHd34mbPm(7[@""0,(E3[8bM?R6>V;TTXOsl%p;%0_@mgd<XW]KuBP3aGjPs$<EJ0qT+Q9&R'Z@8]=#CKFD&UX2_7!8.T%JuBPHF!%qMYP'nfr>]cc.FO"A?G,A'R7/ncNb5c.K_L)/p1&)2C((eY@U5>Z>L7mn^-Ti@g&PhKF@fuF:6$S[`G&CY.Nm*NlZD)Mc@<ll`b/c%W_<FuqKBR.4Pbfm_fU=afTd6FjCBt&qt]+&a:h8.3Mg@!Ib:<ENV'BfT3^n]e^7"al\7eeahN1YD98E.oo`3uO'o^tib!3C99q/5W,I/T-F#!D[,O]^Em2%%N0B8_7OFquL4iR)KHc%?d.4^R8JpQ0+;2)qfpT$;`<?NYm#p\"Su?tULt'IDOVZCLarE-QJ[PKWK>:"c(I3K\5(nXBJ&]tTN*dnFWUUCoKZ@l?^6Qb_9T0IsBBaE4]CT@a=60a/m?.))'I(2^gLMC$Dn8BDauE84L`O+W4!3aL%<`f<$pHZ@IPDF`dKuL%%Gr8u"hddlEN)h$+d<71e*f<"fGOGco)=o7I0`S#d@SN;[dKBKML)LMf<(](ZK>qJG+D3/4nN;$O7N0unuMuA:Y-Ds/Y@^WNZO.Qa?9W+CB<AcM\7dA6JGc:BPMa]!=TftI<6!?n%19go^?4oJ`D(HIe<#eM%CM,XMD`YeGeK3oUB0uTrgjBe^A]eI0H)7,rK8Bm7F`n.I'O+2Fl=g9.bjtLYV!G$DD)oCd6UY(`%!0)>1VueJ."VeQUeN&R''8$(g-KE$E:!NZ:f)hLr"cX#3"L'-frU<+0Dl$OB^q`-RKFXo;7dFhcE]l)?7GeB(#Yl1_J^!Q;%IJ*At;&k6!>\,7V)b/Th_;M>/j+6i;Bl[9eORuB-7SbuWkh)C8rD2?OhDA'5G]"u<dk`o7I:"8%Di5#7W:Q::cV.NSq3I<8t'qMgCm$DHm1a+j)??"u`[T)2.sLGan>P1[+inpi-]$?`7/Ol<WD0EOEC-:]D3qYq8FjV7$o/_N)U"eEU]ZjakeD3RG=C7PY!#&CtW7F=B-2KohUQ'R,WgkR0!\tS`=#MeY9=SWAt[^MLo:Am+EAW(A92\i/rA1a:*X6HZ$n$kmhd]t/p?Sd,rHlR`"k3RN=_KFcD9'ND8h.6P,LPEib.*6VF\oB:(?RP1a7Uf[4GUI?MbIfE?>%/G`5#a]L;4rQ;^T@hR:T;qEUWCY;7s9W":.0,+MZPYURKbe)[C]fL>@DNM.tgbWLhF#`&hrMBj[[@t:P6<XFnhm&2UJ@0e-U)ADtCTPm4>@:WE-;(q/'f65atq89n-WET/agIb?%Zf#<Lspk"K)!,XhrG<Sg3@GD0[uBY,Xc<)DK@tWl8]d%6$tNGIGPE:G:mFl;C-Q+%ueIkSRjAf8Ne^<,>W0Ro;(fgL:6H\^T4GV"82`R]2\LS=R4,'R.*((p\B#a7fq3m8\0Y'b]e*2aca4/K+TfuCR-\u/s;Fl,-u8Am-M0X6.VO9bamF84(R$G%gfQ"r;2FagQqE)WG,I5W^jWj&N`=40$d;"(XA>6$gMFu"Pc&Gi50WKQqng_`+G<X&1]CIiGlPicS57sKF!3d@0+u(LL:Ncl;mt2r;?t5%WJR8:Jd#[@&rE5_Sc<aGFA\m*4:DT/?3+XF#A68t4oXOi7]WjBnEDf#k>8dj;A)^msb>1$Acj9[TfJkFlmpa4DnYcM+!ihI+k,or96R].Y>Nc^T9%PL'"FgJL&d3^Sj/-,DK^f'G+\tQiA_$dWR_ma-:a:+WXb:IKp(2A#,3g+sfNAI1.Xogu2RshpQE"3P%$?^R;nl<(aiN6PaN[&Hh]"`!/]a$-%oik"Rr6u/--ulqohs4theS+D#$$!`5qqK?Q^Ac:U=3W.F'c0/^QMp#YtFo.s5W#R9Go<Zn_?UEOjRQCX&e7uRDi#cbYf1f]S),o1,U_6a2)^X$[FGFfVA;!ps7'nT4RM0q:L'b[u`Jg!@gr<*Bn+;*DEPk03',Pe@9K5g#&Nfkm1oAA@k^jLS94&5-_UXh8:%$C],"^od5Zi7brXnA9=cG8)6`ooh.-cV"k$6UlV"M?&KIiY[.5-3V:Ba$D0VI*4D7J`I?479WS"90^0CFXPfOJZC&%LgP$fM9064sns:Wn6DX-sDUjGcogQQbObHBdlLakOC)g-4Ko<a56k7@&FM1du[lG65PcgQR1;72]>e`Pi?37R6u$Fj>9O;kJ?Bb*,CTt0<Iq<SW3[b2K(87VcTch$WmhcAW[87\`R6@CN-uDZV!8;@-0ko+$*G.i(K648?E/j/J:It=:ZsB(7WBR_H*VS&X#`ETB_`fu,aV@k:QheqnE,oOLAn:+!\=7IeUtFHdM=Tj#@T1^k39\V\@;Y8PNLfde>Y"#fX)%beA;fl+eZC7cPM`AG9m!pe[AF*Ud+s[\333+?-a=*<k\;d^Van:FSofRi\^>\gs@4MP$E\[5Ns6&FJObSVBF0aU8-.uu7@I)9/Mb[R&h:+SquNBo;3d!Y'#p&@cg9ZRm20HiuNK-OUP<$]O@CK\'Xk#*7?;e%:>R:L,-HMc*17_eVtW)J5]DaMF0]1\O[f=XT2s3Z7!hN"j5jjAWS6Ni5\A!>kbenI5B6dtV+`kqg"jM/jKJPo`=!jSnS"Oq5o!7*r6BB.)F!Q<]j%[h<J8kgfal]&?kak3][MiUZ3+7;h1jPW,Pta=Qp:e]lOXWNW@FgtT0NflQ`oi21af(`ZXc(gI1J^5"P`[u8MH*317"qnXt>Wg=3"-,jcgtc*EqJ2K<uPu)$`)+6n4G)>,7iD?6b_T'gg3Kmmnk;uL3FGNa@Vfb1?rUV)`)O!N+X+u,jZ(3Ae(^'30.Mni<U(R@+6atRntYok.-id4#6u<B68G`O^"6"H$,7\JZLVVEk\;)fG(MDo(4PIOBh/$])Tq$H8]7h;*)XP'j5odUG=8!PNhO?O?Xj>Mo=E!n-:$KRG#aNACW6$j'/A<2"7WVY$qoS%FT@]+hh,QUU9..O`,9jn&B=92`fFeE\iQ%,K@]!8CLA]&2VQoCA[9a^3mcN-Me_LQ5%foD5u/iPV!0DSSkTK4NC=>O@imqfM!&\&P.qc2"4*?RFLS?Q4_4Cu+W#bIg@3_\?]dU=[.6U"`7N790GgteUU^-qK",EdU1DM=r:4"KO@]6eBE%m`=*dXWI8=6u^K1mG\341%^".Og=Ja_qZ%ra6lr_BWqhTdrs0:NC$TWDiPZ_],b@DeQ+"oRG+]gPNh<G;^>b&5hE)m4t3*A\Bgdcgq>%!kVcS4q2gaL+Jjj_:aN-35a4hmn1q"gYd78.E6&pW_S^!KK2])=M@g&>0Jj/'ut`talFP+b;EIZ0X:%tL7pq*]E*3[8!E$+m?/%ZZ_pASOJ,;lHZHt>>B`m!'%J3$HON\[LPPrS[.%CT<0Hd%%q(.7m9(s+Js4&$8gmP5_I$I`mH9DWF.J1"5O7gXsZQ5X.4eiF<P`AFD@`N1C/-NCV%B,Id+Zo_qT?<-=u5hdu`?l4Pj%cVXoa8LHX!:Dn3p[Zo%Viuoc]&J:CLlt;g*:T?08L-A3V*KbQ:76p&SWq@_dsti3%*%QiD;2DJQ(8h(K!@WtQ^37fXSd-@j\AIuL/uA#&^$sCQgiD<FF8*+FIT78/3\BPBDH@_Z;pm&Xm2nHXiMDq*)6fjDW)d2q,O>B,A([oheOF@&T6^"s8_377I=Z*ZBN$Ka39.*K%,H5)`F9AfI./)#fC\E]3$%0C\.WSmH>WrGBu3l]_86n.GR\Rs5iq1X?0@H:'Z!Y^i5I5N$ipH;Z+3u8[m)%&s9:Z*m9AJ=I:J3@5VBE,SdNlLDQD@R+WdM@(,fdo6jPF6FL"\+`9V0>g`KX?o_GRf<J(?44]DnY2oqdj3]EC*CeXLl^'Q5FlPjJ+Ej'5DR)s3tXleL>cNKLck3cn;oiX`k$>lB3sN.o:rXFd3TRK!^?KKMFRIL-rbKQ6W3<2M@>@9W6mu_Y*s)]]atO)bCp5LT^P)i6`;GQpQ"@>o+*JcB2m9h47b7dY*Xb[JLELaK`^>'5+a8jWI3#PW.Q=-[Z1t]YgBV^+\ib,g^;#sF>\Da*g?P!CqHGqWi]'iIomiJa94/I9Nmdltgo`@bh0Q))Ycf*11(q4,Ob/dba>pdg"oI(C#X&@^.Hoak2`m2"B'GR;n5Ip'X6l'K*8oJ)J%ZcX7bm'Se"u!9KQE1n7QZ-jpTQOsk>q&iJ'2ot.CHol>ESU4FM-m9P"K;6d\eKZ`0[KqlPWP)k%/%k@uEsZERr_Z@B5>#:M50.Hofd]uI>'Qnbc.0BJSc[B+Fm4J;(#H]XCuhKqK0W`GW'@eF/XV37\@maOZa&7X[._-Jt:R?.u7>-'m0FC@"kY,7jAt+?i@;S-9K,VWJG=XX6Y`lG#5be!F=NPc8PORK_J)O,^X'KArL_m#o`0PF2feTn.<qf";&%tCR`2L+7"/-DP.n]l_e\N0fruBs-3\U:"&F1MQMSg\#edh4tDe#FG:0It@UR*fDP"8#F,Gph:sL#7#T([oRDhfQH3J')OK!*X#fXq>rK9;eh=&B@Z2aQPWWGS):``a[a=?PRrhhp\a2G+H:rt%$G:rHoo#50LWs8G6*]mK5:=iW5,R20.;YL4EIG+>a%++m(utq"Mn2S`RG6AQ+KuY<)fOX,F'KM_9C83pf_j>L1A_ZNGftZ:jRIkUZ=G[=hK@^Vjg0bCF]'T#*>Fh29F\RCmR!P[a0+X8Ut=R>*A+Gu"-(21Nu68]_.u0+$CL\!dF>EK-.PYXL<D%"\[a?nUEs>!e3k123S=*-$PRCIF$>Q``j^@H1]JFSZ.Ll!sOat-_2-+'8lh+H0R%5@A[pJb3Q=)Bh+g;T/]G(n$\s'Lg(Eeh.$^8J?#uZiV!6O+P8+6>NhD9s#20cO7+%d]Lr11\Q_c]6[d,JJKu*6aVfTp3FF<<;"/QAW,Nuj14OQF9LP)0/,k*Y<p(Q(X_1(l$F)0%q+lcWdjP<plr^4WKs9CX7t1D%$U4XP0$]8Efk=,:ThTt3L/=*qNS`SnTA=ckjsA>XgsAJt)tQ^mMo&T`l+,YKlT,)GSV.hcEEVM-3hE>R[5!FGfI8N_SU>#g,r+%9dgs.ap\W(CnsBX[)JGD9">fAOH.QTf<A;]55UDr%_2-.nt".`FNi1:=/&<.H8:4lGVef]FFW+h9?k%2b7L:B;B:'_+CZ/f?RZk9:"t#EhT&=^S)]M5QLneCc\nt_?.P=R2u0iV9MbeA&;4L%nH.XbF3G8q'6L`(^`oiRD3it>[O?poXTPRl`)*tC>'!`HmU9(BGb+fLTpC#.0=ghO_?C%5:!IEhS<=I<nht/Ztu=38$hSXF9n_ru9I=SV%BH[Y?W4f:*<XpE"?^:JWI6:;)Z.7IJ%J@WLQH)*A[LDWRJ&oM,$D_FFT]2_Zc;cV-Not3;eA\ANPQA@SNYuuZhSIuI]e1$_=0WTD0e/JMH':'Jks'=U3o>NVl4KV2%mPZ0enr\jdFOR;;4`?V?uao,#'\,Q[@(NS/CREtD3Z+2^7HEb.UWF=2<4(.1ocqBO;eeis+HEm/p"=UDdAPa\rR*nd[=5iO?3JH8n#TD>7/%k]$EMM)<!Oo!Z$^.s:S<%Q'HY!s#JR`pO^'W.^HKe\q[g8%gtj:4e4SujT,E2h^bs=DtPJ+6nR<8>"I&I7E9(f,DLeMQL<G"4#'<HXHB"YIV#\W%S-c0Y=rlI3s.i[\Ji%`N>eI+bhH#bc"6m?-^7fQBFjf%Yi:mu2B]Ok[kD=:U>ZYm=KHP*AIX-1q8F"-o5#V\[pX*pY5t6>"pZO`[65\L'Z;\Jl]M1idJ<9r`NF5?g["$p2N6.s--KE^tDcX@$COq`R7,fD$%7GKfK*QG_P0Ijb)FBPdRt?CAqNSqMrplfaOF8Uh53M0O$D48<p'+0>&4$O1%M4O3k6N'kKUIJiN&NkiP_/WOYVPWUldMlrLmAN\i<`*4;9tFClBP2/dhI*eiX#faUQ&>'jqW7$@p*mB5CeMmP(ZS"n46<gn3ZR99\p,0o^r):_^dsj7*7?>%$tu&BN&.!`_W="@p-H_6PN8F/$g9K.3\b14DU.F)70tfA1>$Omotd*49Ck;MPEu`c->C(p0hN\jJ#P@XDOV*Bgq5)&-B%7m%DQseFO6=nKl)sn<FmV5`o0&"!OSAZ6(91UO2-*[@qo-&$Y0]rg-n#DV_DW(bL#VMl$-:<fA2X-VC&4-lOK4OGLT;48;V="Fib*6d%]fs')@#Qgpplb^C.0:)P2o9tJ$ZfX8%ZAcmN4hL/4"cR&,[ic#S*a]C#/;(pT'4E/PDai:`p%aKkmPG^^H!`&f^UZIQ[8SP?at&Gs2?L3kV)VBn"MT+"tY>rpZDJJ,W,^U<J<(Wnb[4=;G'_X(cD%,L$Y`nP7&mF*/p1!-?/0%?D-n6k58UZB/Di=dJO#FpK&$^7a9p\b\jOVLL:feA@jrAA;NSeDn)pI/5-#tatf'&JZ?)9q#Xi0li^hhc+$C)`g_!q]n0Pfp4piN:Ce;1,:ubck/8]5@-BC?nBI/fDXqJR.Yd;t0WW[Q8S#88uo-f\sO>+Mk:#P<:`Q0-OD2ZW=8jU]074+L*Nd,P;V$7I-gP/3tbp=-.]3tLE?G]d#j5In.EMnE&$rb$:BMVaon,T=:skB7/`o2/M?Q[@"rj_"bs52SmkK42"S^![c3a88L_aPi)0/^55$HtRq;fX)YO["I\fKB(@Pl@AH,coqSUD>!e;A/8$P;9DF_uZb@KnnOiU8.c!,OS(hU<^:%e(jjF[ZEF$Xrq6rdsu?U`R/CN%MaDER20aCI/Ras$S.iQP,MIKaDtI_-?Qj]'Z=9@+a's7?S.A_lIo;F%<V*<p[Sc$g90:XZp41@+YV3&.R-/d:Pm`:RTA#>#aZ(/XqWej@1eEY;!"YtbtjkL)CEt@Ph<d\osd,d.hqh>u:cK,`<3VP(0G/?2hR9l4c!IbiRCJ5gibCs;1PFjqu%1GS&>Z1f<J!F%=!<)=Y`O]aZ9O%:s^+da[clW&!*Vc[nh%/F]Sjl9i,S:#H)EEUm;lPc#uW5g$@B:2o(Gg+WWJ'AZ`L5,(k^M>:eR1^j;UX"=_5,q><G.1/I)9:a\Q2k[]Ki`+-QcqREKf+7";tXS1ApDHfpj8go7*dP!#lS\:%)Q5rOb.KBOW>0Q0/h+\S-Qt#$d'''dKD>75?i.*K-@RL&?_t$^C^VZho5"h^o)K<Va8TZ:R[]`h<WXK[>g-4CMV"q$kKAZdS50GY"D5UEbf>b^(2m/!r+NUA>#oI&%)p:_'EA5"toViS,?=T!D\RFA@tKe`[]#7%@X!eQW\<WH`-8P;R29mcVTn77ed`V`tU?8^`ecm6`P%*e=Wgg<RDD!Fq\J##@aK9IV+T=C3gJ%1DU2XlQiDk">:<DDq*L=DZ2XTTZ\#V7C](`_di"9r(m]70_.o:8d]M@(VG@Saq88-gb<7fn.J`<UP-$K]AK%n[Ncr5o>`XNl#CU_+*Y`Kh428SefKJt9d8he;gIM;udXQO$'HhjFMMS-3<!rG+ua<IJp0k*+1RtN<ZTl9"sgDW][V$^mKYgtJ2g.jaYu43Vc[4$`\.'(4@B)"/+Ml]%"fNPNm#ja&]X5"R`-=c-f#P$b?pC%f\n3GEo3W[J+pBT=?Y2LQgb5%3FA:H1EZSPGSdWK#Q.LZ!e.TKXo0_fIlK7f(t>3[j,dh,riLJk*S2=^^$rKVtAFZj)(l:HTknpdOu)TL_6-$N_.HQD-6AkT10:B7V%G)u_ge)Fr&_>\;<D<WfG%Q^2ZgAWSe-dRHiM.;_eE+Lt]2=g&LB)aL`\c)r*9ZHGXZ='D@cTgP%OAE3B]b@U(dT$f(>bTN!3LaEZ,!'",d?/M/cYn"&@JhIE.\[F!Gt$iGc1R#6O:N@I9O#V5I(^NQ5Tk0#KnNNLpWi<l-]b]hGk@fE4PpgMKO<(2>Z4qS$B)D(1b1BhoKK%Ih1_X5arT4$NQ=qEOGLs7nO_Hhh#oK*Rh0;L$X8BYkOC-Ag+Oa[HMjECN0[gC,(##u6n;/\^A,UA*MD3tIW'Mgc]BCVL(9a4SbqKmulJ3#jkq4"nckcf)&qBP^8CH07`%l'BrSUdqVP;&1j:`bmoTB]+CSb+O_5'KN;W$7:Q@Nm9!=nk^E:-3QC4,hT54.=&5H]h(/AU,bRP\Q%HLo2+Se2O1fnU'H62*[b8Prcp"lQ]lKLT(GIeXPN=_c0`t\1q$p4beK$57h.IEM0O]@bCPd]F;'+Ut$t0r"n(mRQcJ1PF6(Zl%fNDm<daH6)a(Us-0F3kf=@LcY%E4`[RV?un=$pQb"J-5r6LNPN0UX"j9VB(l(&B8$5L&!I2pZ$2`@X0m3[%lDTga@F63iIjsUV>K3k8F"C<d`tosEIki!=`[#fY@S-j(h_X!R+RP?'kZtPGklq9qa=J=t<JCQ%+ns2JILQTO8X;IV2H?[s@CAZDcSLp8/ZY-cg/*G9.#b[siMga[qI*7M!$):UiUJ)HlRGg+9u"r:=N7@hG=_fDS\ih;b&e%ic8+Bk`%@a6pWJD%.Y-)d\risH[fsm]X7d44!mW/Rj@r)ei&LsM:V'jl6<#)=E:S@\F2<q(JFhP@7On=hg2;eg!\fo0#dT(3cqPclB4Z)8M[W5gS1nf4GCW,bNf!88nX=:j]Q,C>dOhm(D1o0gq^0#R!2JD8K;i:2/CZRN*/WHk&2[!#9+(bg(7p>*.c\>bI\^+/KFO0UbgUtFuA'^.fSO-aAA>e_-(MeVPnEWffQ?7G:Ap@UKhtp1l.Oa:'\46jN,Qhn!G&^f!BrC:bpcq`]g4@nn6QO585nQDT:V8q37ABM')#d.j<X*]qND2`h3TsolWC-FqG"45pg_go6\km3Ge3R[Zlb^-_a\TQ01nr[*AGOO49WU&I07*6[;oKPds6#3n7Ss]kpP$/H\uJC#f?csFL[D1mLG)iC1&"!\oer;-*VU4U2)1$gq.Xb>B9Lmk(9TYTGQbX-S!GS8XWt>\\d9g1^2*G0\BXSV(l':3p!WDCoH\+b;D=&Qq<7(SPDMGE;29[gc@<]7H-'u'm[<"/_!fu;quTaL7VNp,5Qr+g5C%`=&VQ]%n>^PeH-eo<Wh>'/$Jnp`1>L=b"jtS6e`.E*+5@dLgds/2gnfuWg[s/@is^o%:'#(l@#_4PTr(kLVH+Dk"7E)a8pV>TOIZ"N>oh&-3VjLWh@oF]bX&XU?uL>iF@W(+:a]3;l.WML6"'@Ag=*h2WP!$7+1A$>tTmn)B.jP'HCWK6+l)Q;/7]@)5DBoV_PW=>3;N8V^+d+Sm%ATK_^JujVff`/+']S+/1H`8h&`5)78PU\[rYZH%HXsUH3M]M(+m)8l1ruLg_%cuUBsu@(>#(0L5DV^oKY/Uh(?&]V7nQP[H$U(Zr[)/f^uY*ms:?<Ok8e<%udKjR1+'&[sLLj^"F_KQJbIU_Q20fZ"c#PI-Poo>=V?`hOK_0sAsS;F^=eWCfdEOM+-N)e[_V,aJ49"V3UH9QAGJL_iZ2Hppa9=$ln1(oW8HVJ(&^Xs_q5MdZE\m%4&jc`uQmoJOBnZM<=LnV4n2]Cl+Cu[f5)GGV+PC[(q=G_nAZ]71TjmpJknlooicL.D_NG3*_-(NN?%Xd$u9(bk3Qb:/@r:SQ^+0MtUT*7j``'_jY?p%A9XRY5G(g`N@?NC;>IZ(5djj\:ea.pR6q-,g8rF+:VEGsPmT`A=Cp5M5t%UHLk>7=r8>Q<PLnaXRXOM^<m%]q`S^kDo,@a3@M:hJ+GtHD=@rmSLZ5-!GVY6pN5e4m`@`SVDU/Ef/L2.*CAmd7c=?`=tjUc>RY?JW8hfE;`3C0DQT)4tXnV^>fu1XU8[BBH'"9KKXK&.e2QWiF_C*L3&l>:eJG\OH9,$301=M:FqS\(2oli@=foXGg&dMP9=g,K"WW]65UDl9OM'*EN4^]I!06\l1#l>jSE\NiJ3r%cT1Y^q2Ur!3skP7OMgcJiRr6PrH<'*-0$p=emAQ./PpSX!#Ri$_LO/kO-rS4Zres0+9l1P[(%RMDZJk=T&SC7%Aeu1<Af-0^LP$7U7m:lBim:c/-d):H.rVI*L(+9G0FMlG'puCl<YbeL@C21JNYV=k[d$://]GZo'("c4#6>7tB`ebu<'A&(Fp\Yn0(5eQ_PfQ]BFMN9.4J1N.igN9_ZWg--,mXcXcI?9,r[m"I[[=W()15eNa^AjlG.koMVGlT*89N;K_uXUX=lMDrMGc%JsS/jlE$07"i,!p/1n2:^7kP:p&e'\'.I2ON"&[*9A94M:7SaAA%EfLd$h-Z\*&_gfC`HRSb5?m-Qp(8opuM>S@og+AF8O5WR]PngMtl9`#\-69R*_bEFapPRaJ@m!R9t6N?V0i+`[r&HWT]1&l[3NiVA2OsX\_]_AMM\%2C(%jT4)%n9s8;rJ]`!.+eL)"),sieYs]((ttX-X[;OV.kO2q.a/Wt;I28,2<dnI"9RnI*PS#!epEkr$pc7SZC*tIenC-6YMJBB%;53rW`7L+JPn`F`/DM^0TOCkir3rc<RS,[V+[L3Vb"_/\oScom'1pai'Q[]'8]oMuq!V]<hqCN;?ZVkh^k`XIO+it'BtG\>ARNU=,N@5#M#Nf0Ja^2>"F`om^!dQg0*`kD6$u5dNBsla&qWD6lWC^`VG,L0$:%+j)]YDF*BFU*-CB^nap_Zr7ag&N7IU6O^!NfB%$RiDh675BdE"&Ihi'c^Y!9K[H+PA1Nur(FTP=+KAUS1(&A%]YN>GTQ\uUlo`JpiE7>ne9VP4\>2t:UadX$4l8eX>2+.pE4!SC*SF:F+CIFu3Sq3je2E)R,uf%L\\kG%O,@:jD^R\s%KY<!kVuH5#7@[\PJc&?Z#B1.">(m_B2)e12^YCTuPN*7i34"u6O91?p9)u3,g]N=Tr(K#F$mU?7dVVn/?/ZYg0@8?i\-[qN@X3bjL?YhSgW\B)MMKGI.E\.!Vs'lUh]o=r\*2\@INmk/J,E`ebB#Iipd%_#26/(D*S)d#nB4!Z.aeiG;F/9\(N2cJACElW0ZV45eL/j[\\l[9SDj[S;S)rr%jJ19bcnU`JUmO)ubB]qNdO/NjgQX!<&=8<%._4fuqdDd`="^uo(]7_hCI2DiHcCZt/mU0=F2TXs\KPiW+a@GN?daG>X$af&Ye</WEe460g,G%1[@)E[j\"NVmQ\=lORH\5Kes`e_@029/K?M(K:r>\RH]2+c)%FdOj$L'KN*5e1&ANf1ZYBHdD2bWk*)#[%iXU0e!X5=`BT@UFK.Gp)Ikb;$fY*6<i61@L;1ne:Rs/NHkM('.mp@h*(PU9sf`1%>%E<[kKS<)Q(<+H`RS>93pb$[io<XdfZLO+!uV<$[PHie`lfLDD2`4c[ekTB*kO\%`=t34>Dq-.uMCk4.\^QdRS!ZT3j>3Db_7;>$=J]%?rP%K*csRN"rchBs>oc<N>P.\rO;`CKgl+h#>;g]sQ\!2"MIe:n<nb1b&f1)9TI/VcM50HE`kJ?4X8^Wl=]FVEmDT,mWaNYrYQij.QM+`haF$Z>UDlQ@"e@Y+QhXCU\_QF+@L@(oKS(E[3Pijqrql]t:]qT:'5!#:Td+)&&G,*^N:BR<0"h]n`>EURRtVF?ar=8;N$>=hgb0QT;F+Tksl<%4M_/9]!2LeJSt:8ZnV',;S;uWt6#m\X2]B"Nbg5rn)+uS_+Nij8Pt>cM9s+IYl\:c<m?)73Afh*8K0k@P.UapMO20JgNmd>P^$$9cDl-XG=@;$%+4cUsf]DO&tuu12?ohRSd<k+"T/qEo$T=9o682Q$o'g(F%rKE>):hH?SVM.t.Iq.Q6@QFEF;H(kL"tm]8s<MHa.@29eK4!O0;gR4E@_PA"/qrPM6!oU@/\D>pN6OsgfFkP0s*LZV3d3AGZPN\$50,/"*'%P,1Ktfj9QSpB9lH&:3[1?+;]uI[$^:M7ih`N!"-BM$oh)Xs6_IUm"lgA@Qt1>;]UkE\)eK3FFUe3&^hNbNVFN![hZu$a,K8b\SqfoE3*:.?,/J:tt+98*B1QTE5P3.g!$<j:^2M(d8k@+(0"")X:_a@c/Zl[_0oML<;pdtt$u%kDS]$Or1M?[k``5pmpudT#.4O!lF1^tjV8&c-s7AedVNAis_5[-eqd3j4#c71PLp99mH]4G&=,t3Ln'7`u$Z6HonZ6GD"$\WTN;@N3eX#L'Id_E*cmlG3/T,hC:*E9(80VZV8GEm4hVGWPM[5`>#Hh+Tlar9t]nDbrgoqdlpT'Eab6n!EPD7m2Sqk-uTDcc3UWd'k9#f.Ici)UGt@<CB%jF'nn&.@mScB7@Ca\,jkj3g,H#`u7L<r'd`=/O>JS2&%-L%GZ3r/-^n1RBDP!IfN_nge80tLuQfi;'LFj5g,r:=9b/8_Su=ce=mR<2Y^*>H7F=Go2s+3eb8/J>)OQ@3!79TU7+8pTtjuVO6oOkEi)1h,.?P;48?qAYY85.,@17&/[mI<6pN!jVE3M$g3=cgOH2im)=]\uN*CIo]T_#BkJmN\[pd./i:'@d$i2q<%F8VMG'8C\+)._8,$R&$<ch9nLPfd+A03cBYrN_SML<'&<-/Ml>\<pSLY()P7F-'-]E];j1K>$f!75TclI*U5F9Mp'C8m#@j(rQUI'I29\G&C[\c"oUW1122s'9Y-LGcB"9lp2RWK-gZu(73$%F9aBWsOB("VF@DZYP9Ju?059>a;;^(8j?4K,d3_Zf9"58H=_)PU9EJ.1g!Qa@jr<)P^]@ool[&0WBRp<OP_3*+Qk[rsMd0qgWK5`(/6/7m)+Q+Q)$.TJ6,Dhp4&eTHiDDDQosF0fA!Vj^G@ia['>\7X?iO$o(Qk1Y3VKN$sHe_I+K1*e4sh9pS47i<(0A_7("r$JGStmh_d8m.dlcjh`=]3=HZVr`!gVZ]X*\SoUPAS&MB&M$@3leGEJ+n-.iDB^3-:Bd$4#j0nNp&k."n'#F"l'=Y]+(b@b$U`[U0L^Q*=L`Q"`elb?Ok.cG)@=^]f2S)2[!h.u0$G;8+,E%Wi!440gu=;7cErl5`st'ft'oG\7&LRLI%G">ld.e(a_pK<H[NI;;7DIbbfCcR1A;MT@c/mOn9b]T[@I>-(E@m^B?Xnul;mh&\+bI=3:Nc$fo>s1ZtF*'KY^[1B803MC9U?P,:'L#9(==RNUV&=/k\VM-HYERuGUcr;&j0dc3L[bs5PFdoDc@rf/SGEutlY%$cTpP6fgdkUZo9W=3qT/E8\O'tkp-fXCQt`\&1_t!E%;\^WO3LZ7>0ULASR1umgGI-n]"EZZCYb$.j0W7#+O`<F%QnL:W<([ZTF$bogrK#PTfie":\hA5<EK3iN9$_fl_XW$-<oNr*bDikSMiqoQlYCPiZ7\)(Op\GYJQ#U`PF*E!PEV4b,a6sOiZ@77cuWp6BkGuc<6LWru,`*9:')/tej0-CMho,@f\PL&!jlZ\;@Wa.0oBem6X1=0XZpe1jAOhRdb4(E)Xg#NHHN)T0Lgbshc](EYl=oifn+N4"]o'=J7'^>;,gsC_Qns(98'\BcHR.)]GXoj3/#g;^%3IBtP45j<C2]@K`/6c<#0FEHh[hcgN3'1n[)>%LXQ3@cE4X9h7DcoYt^NVjbfrNCG[%[LfK\n0\t4%L]P12n7Tl8>+fIZ@;"@(q\L0r],2e:u!9DOVXfXNttT:>k0lI<f@d&WrDTg'WoHhjf!ueW6p16D71U[(f$PiDOf-!!_=D"HCB_+$nn!ra%A<AgD,#_S%Aa?9EC1$`R(@E34BZh.)1;8=tc,eR^\eTLgY"ut;ci_K`sjTW`JI*>)-PpX:"D8Y)!i]D1S@b"T(J0RprJ@U->10eYU,Gq3I[ab_m<+WF9;*.)]gFF6krk]07GRt5,0Ddn5kesO6O8]o>sN63hooUQ@:1T:t-HG6=4W_od0<51f8dM,nnK+irDF@<W8.rL%J]0Rh5)X`iNfB#1g!/WGIMYILbp6.ZcG?^8euYm2u0A0*Mm=5_S(F'+02JEkI1K*K3Z6rI/RhG&9>Q`BI9jb.oK=-"@#!*ln:\OnE8C_lB)(ZXWj"nQP^Sb*m]YRjqbEQrL2"8L&\+8'B@1MI^o7T9k72ce*o_X[&M_R/DT#IGO6Z.jQq)RofjtFN913C7#OWT;.P5sC42FUl;J4DUZWa:BU/EN7l=d%%BTXcnLs-,u$KsK-/um-FQ8@U&FO4-]L`KM@EZA,^FE'RRCb\G8W_&6/:4&4(l-(?cj6?gRE["`IJ\Lk:B4P&ke#<7eAa6L&X5="snjrm;ksIp"%p*<!1JO,CJcadn9i;(b;E([ge9KE>=#/HN749hPloSK7G/s@#\4uYR('e05jT<d=H-8,:Hj=.lSY4`.13`nHG5&"f\np9hW"VT!OfKMZ(!bRnXNTVD9ok+Lf,[(`8_\t>@(L6c[ID0\I=.n):TE4`mJY%;.ic/_bgC$n6])EhK$,'M*@*O1>-o>feI#:uI)nOi*MK8>K?e9E6W)>bcanBg5@3o<\P(9X<QBKQAu)&iKG<Sfd$?uU_,4BpeiW-a@HNi+_.`r*J/UA#>rlt';O)EtN3U/^@,L*hJ]1)omA\<<u.S@OkAS<C]-j[XR*R!YZ\A;D:deqn%o@9HAjl5b#;tZr9'!q6S3Qp8>M,W?+IskFELj$2Wc0sl[uY"3R$P9(e"k5$IUN_jL4l*9nG0?pE;&nW,)VIj>"@(5.N+=^Xr.*TtbCiOebA\*luTi5\AVct(`^]J-hHctC"Cs1Kr[4=+ZQZ#c-YUl_r"UU\m"cL<N(l5XBHH.hH`M#J4`,EF3quWW?!bGG&9jTO*"paNiScjC(O#P[r*GC/qV/J\FI9G./9ou/I76Ik4.C%EiZ8UR-7X#rkON_Lm_,qIAf$Uo4X?!\<3=Nh+_PMk5Wo1k(Q2nR2D$cggtJNDreutjC6t3n.=Qi&?fsN8jk#.A#mNA]2?<1mNbu)!T$fVmB&LW$CqNMGV$GkKnXN&G3O7=A?lRlO[t'PM)8_#c-1C0hka%atXGDqDroHocQ=!5Mg#CfgrY?nNaGgj%7erPLkfE5uq*nU2OR9VAaoSAlDFshKXH$^Rkk:XTiBT=K3.uq7nsp`m7Lu4.?(lbeqZ]i2ZCDJ48uEGhN1]e/X5[M$r$=1O.M0sD1jgK^)D6^9R>K80:Pg_;"tK;%9Ye)n3rbFg^]YR8He$JePh3):f;/G)\i;Lcd8Koq4nRoI:S#0"*ppf1L6[@T)hqCon!HtrXg=gQn!)-"7_AYC\IEL"9:a$gp/%'^(J#,!rp,P:f=6[&6N^dRZT%K\KiT9=9eSO,p`ib"-1r8n]-a!A)l:%MUA?*N(I+2%)kU#!6AUala)e(p^9W"kp8<3i#1KmBR=;!W(W:G#(Wh[XEjL@e2ne0>!(hp^(95Z*dGLIsdCnph*Ft7T1)kOg>_#hV4@p*oA2mGif/F,\\C`+mDa/L^G=@<>8R>F%d!OY7#%UX@B0s8hBSVmk/3/3(%)!6dlDEB$;0e>5c#ZWV9gb?'1U"'_tYhIfM2GG<;`h1c,X`YDtA(k)$OBS2AfQ)M],\h/,ZpcSBZ]aR$*D]I-EaZcJgr"e$AD.M6BnWN?Fr)9;8Mfl!?q]e+U8fbT^X0A.(GM`!9j$e$[=Qb6Ecnp,3mbm$KV+B%VW1LU&&QKR"5_fjn:ukYr61cm=53H3A@^F!,^&/g_^FJ*tTUC\F]%;T8,DH/bJYqIenISC$'#Tsr>MjYDI7[^i,E^M_'nJ.*,N*tB/gOT!QooB<E^QK^PSqLgl)Mp4oN+8THI0=g^14D38<#H:BLaDrQSV&1'DX!`,kAM;pp>o?8513K9ul'0IbNC;uY=ciZ-VZ]Tq#/#kQ#LB!5JO0i9P`g[\H?)gr5QAeu.81L(;5JX-RV=!e(,2!]W;=Vtm;q/OR&36DMhZT^#b5&I`aG`I&PjE27":Leh\\0gT"lA]R&eG]i+AD$4Y^j/I*]38n)=Dha:f[Jf[2$F1:20*6,LGj"Y?8\)B4m&0E9]Cm3*ibZsIO88g^BQ'a7JYR(6KAN)KaBhG;BNoPg*goL%d%H&7UG,`(.ke\)D9ZcRJ=Z3HSE^jP'S[SS#:okR'IZ?k4BA9h]Nn+sutFqP!g-5O'p4(^3lA/&T_#1truNrW]1[5R"M3=p*[uRQGeB`_LGZhdROm<M3L:eCupD,D:%XZHFqC,r;aEk[H1,?&mfr'4i<jC[Ig`,TrZ8D0L<[es70c,r$/E\Z#GVnX:b(O^`ucKZ[]Tm*F7:u\o%T<EQ[m(-G0<U81/sT1A4p->b]\25_-4^Mm80N&0o.VV!u0li\E%:ap^kR(X>;L3#t':iG0K3EL-t4u<k[ld^4Q'+pDh)?8X<^"WVhnmk1^M'QW&!L(S5]SqO\>]BB'3JK?87>2?I[YHn_',Iq[!JRtHo4Sa>ZT'[-p9^SRYK`i[m$VkOK$F+jna#$09,I7TS2)#kEDgY4^j`F5[*%"</o$+TQ%pO>O]g,W[MleWADZU35[iiqD].-nkr#$]n@^-=i%/8e+R^qSEGD/Hd$bPqF?A%@hpuG*t\AD>Em%ub6?NUXK5]eItH&VN5]9oHjf?i1rB3#AA=%V,aC5KusfN`RQP;&KiY(2485]PkQu%#,3`\4<U"=(u$m!Jk#!ZnH\X_%pP$fH/a)oVpjX"oaS^>[BW0(+Z5Dt]Zc6Nu<m\j_`n3Sh2FX'3d^Mu`/18/JMsWLk>Toh+L8V*@7l3J]U?YH5Rk6Q[B8(tY1+6`5g:0^i=U8e!j]1f\#&RETuas.`X!9EJ_Vj7s3O^hc.#,"2He5:M;e`WTo_irhm`BI[<WhpcM.=n$0<+,qSfB<r>>gtP8_tE3W!7I+16GqBK`@%&$]98GA#&(/Pn2QZdNM"niSD:!'o6i=$;61cK8E<H]ms\#D(%Y.eBLet+"#([D)So!<H.kLH82`gk%61s!cnK\7I3YiIZDTtO$Jn)St4FAgnR\E!f*4S9!^+i#Xaoj+;IEAfK2d0J?6%`2bA`8,5a<38Z8f:(?]n!'^juYg839bVda&DPT$fu1)ag;L?*_=L9l.02&`7hWX_I8k4EiGq?$[I.YKo1rSKaB(,j<=]ILUYROf@tr>a@l=8t.]!nC[u=a)(\P"(BKTQ,<7NLbdGH<QH8Hs+^QB]Sdf$jD(%)ttJ_%f8Ghj"d8N2=<?DP^?415!%Js>U^B/$(jMHnuGt4K1i$69b(6r3re'AC.#d]aN6guhSKWbT!+mYu6.6LN7!r3>mMK6)q$Cp5^Cciu7_8>@XG8gd<DDeq8!-cD._2u@Y+Qa"9I<7/B%t&la3GSQe]I&cG8j!-:umSe)WFQ16W"=HJ'@f=!$1f91b"TF?r"ICC/m^5?Z+[nNr=1%:_0t[/)2qi+X?ilme6(GNmP@9=kVgM6h8\/f2q$D2stb_);sB4f(D"TQ/ne^R*/$n7+D^ta<at7+J<8tb4R:]8W_LEE$/s<`i*>O<^#t>URQZ<:rmZX\`i:o_IuH1+'GD!r@WKWf$hg4'R/.]DCn]:nb?L$=(EO_41\H-R!\#:`]<$'t/?ABDP"n<fuma*1`tu)5>b,r?$#3],,QXSP@]aN2)#fm3<+5k3aF5jY'63ZUN3/:KphO'!2fH:Tie^u#.cTOA"!@aMBXWrrn7S(Z(CV_K*0lbiXR=\ainhkE50Co=*WCk'c\GJcJ_I21)AE:WKU3$`i<(@=D7(\D<(hJ3=%[<s7\J._0Q,]scl:X`IU(k\:@Y.Am2Jrc/[b:TI03VCjnS"FnDhV#;hU_AUh!3LNZ])jfCeujm.==NVFAX+ku3a+K"](D*5B*t!9T3t!YQmbik_VLU;_qlY^]Ut.7FK!?46SO9/J1s8H*Jkr^@QU9/E6s71o@e7u&#.dR?\XEh7t'IeWF-\XGt?cYm(c$!IG>?')<51JL@9teo79I02aNCriKg?sth9)o0[kc49bs[>/JNltm!Br3kaq+S5n1k)NeW\8kuEPQ:c#%["p1/1)6f?+!-S$iSu^Cl.dBI\b4,\\3eeYh\ZX(5%n``(G$G![LcX.IWo`1e1b[K\!/sYmFP,aJ+CU`0V/qFf>%k'DsqbXk28)T73;7M?W>;"5]dj*Mm1cSa`G_MMU&_m/Ae\<:ZQhmTsMZnjiDZd1%naAJ<9BqpOeQqu`gh0a=b+C,VV.-k>#&_B+rL_6BLa0VEZVN&FrpsLPn0m2%,<TDD5&!76RN`=@jeV"O^:J)K$*`qa:)^$,H%QFeW1YfU3q!W$&><Y$c'LZS-3q&8[2TX6%P"<B/*3u@NPU?*nkX]K#o1h.Hk37VhbNE-3aQSS'GZSCAOk#$jaNC-LP&)bjh*<G5reVA;hBa;gibEYiM;EfG.qC.+cE1I^0\t<h%)V<Oqm`CT16V!j'[rtEIC.%<'JJrN;tbeFW_PEG,C-adMoq;RUBk-m4hgKd1.<'_&ntCI1=KsQ!C(f7;jPdPA$([o^eLq->^1S)2*WjKR!SbV=R`jg=\YF)i4-[fa/#(X4%MI^\LfTX6`CUGS'g8_m'-+Cc[kq.^P+E.&,=><Der$iqX(;JKqVh%7Rf^09kSNiO)rt,^Z'WUq#7G)M,U!8q;F2&RC8?[SmYt3G2U[=jsJ12^Tpk2jn+1>mfk20S:q"dl3(M@hoJ!;Y$(Af`-NM<k9/U%ZVIh%?m[`8Qob:ji><s$qLm4r7pX9rXGKEKTKF^D*UE;oV8R6&8>gl_lkeEo,Ui@!QWnIXGf<Y*P`\M:ShC4/l+u*+m99P/b)%il=>;3)1$3:DisO75Diqb;]7,u4H.eYhS@of/X<Yk;>cs=O[h\94*`eQGme6uVZX^0:ON(54XKE4L[t_J@X0?'B8QZKMUnc=[6AYpPCO]$Vkbk\DP;r;$FtEkFWV/r](LT.u/=;Oe%9-JEe\H"!$H&PAp-8#,,CcY[pjs^,pU4rtF4+F,Y0W=l)Zc/R.*>sD3s626MmK'p(8V<_\Fa!&M_',Mn>O'gA(d.ZS]^r)l?a.njIh,"VV+ds3a.1!kq8"<3kA2_5MJTCj8m%t7GQaA*fO,EPoL==TGk=Z@o[TtRBhLRr:jLj>9:.)OQ059%$.l[6$&rZs<OHV^i+[MpZ`mQ;d7FA%)aCq0_"\E3rL$>W0iKRB;sn:NC=aCU]e"iC'3e/r:"q$[r>Z7Fg3aZrKAsk^1)r)<\5ogea-N8dnhDIm5;Z'[RS?Oq8HA'od:V[dT/45Rp\6O&dsm7<aB1<\%G$X%4,uHj=^cTX6J;m4[,iLfIX5b<a>(fh9l(;Plt'it=J8mFnR9dnT]]M@?,K(B%jLca(N>M>hD*_N[EmopE'd$e[Y@.MF_jC<Z-m'mCcK2`NS`8ps15/L[B0get2ca2HSb>J.PYRKK(6H&3h!t05,fXid(*p'eGP@Sh!3">u.:jDLDL`4GPbL#L;6DU/JTLk-9tPMu`iV(-:mE0c0HO.Z,j;Hl72VjG[*-od]PZbJ#IgnbSVAa]D^.tSU0QI[[giXs2N>ucR-7dKaIjnY`i;p\q3Pbp[q42h=L@t$'<[p`IFJTGJ7$NKEAo&-#&+s!POj%LC4Vm1c<3B-<LT`-4&bc9^2IJ[#OQN>6;e)Yop/Bpq64Y8+=HDA^IuHa,"9?tarW8=AfAN:>C:RF6nH+ftS7hVGW<D)e<7[H&B.V48CcRk&p)O2dOnm4L8pH+=t6./WZ&ofs(;M.n(N<g>Vr-U&f#eV8!E(OQ3k[gW)*f]-9Z;u5\Ejk<go2B.G6(hYpQo&HAuJZ:4&Q=-9pt)iE*=%2:oblKeuCKmGDDWi/P/8KcNs3M#9s5_l!-JT1bf0hcC[XD)fZX:r_sg7SaNX`Z%VIN$ZqE@Qg];PsM"l.PNJ:`nfOB\SBX]hV2d4eU4=tp&Vh\?*k.NXIPU$sZKnJ#`SFLR\<@/?9^@AdsnSs85Z>b>%AEEH_jMU*P3sh5*/<fWjj]P:qf!+AZ,<gHTn4l<_.#fUC.u7g%AZ6^$MeNaJ%T)[UdWHW`LGCaR_mkpOQ7f&kBjEMa:-WT@MHnY1ArHD9L)mTsNOmT.l4o#*t1`T/bmlNfT<T!Z]]ESRFU+hVHV_O6f:@qMd6@NQ$2;\:,ErJFHX6HGgkC,rjqpfmZlL[U3JY>l!U=/AmE(^GSsiM,J*@^!39EVK:a!'.''U%>Rmq9,s"dpi)abi&0%5aJrt+Z,C&I<SdZ6Bd3F)ee)ultp]S&rd[;a!u8bmc=)WgS>KM0.<kPO]atKW=dX3JLsT_aQ4ccZ[l3=m)O$t0,X38=FOD8J`d"tZi(N<)u]73N,W4^^M^guTE&Ln[\F<-`Et7Z62ZWXj85SDLQ0N0OF#7TQ=h2JE:7S_pBWF^9[+c!,jt2IDO5g=Bk@ruPmj4UNn9d>Io;KTa`8lHe$=d#i4@mKM1!Tb`Vn.,*WdPA+!YBh#%*IIE;SNA=)rmi5I1(Z/lFe`j1$G:)Ml9c5+VBC[gfN7J7ikSTQH(1l_;!ro!;H#nntZZ5U9BH=dcN'fqX20CWBS+VGX*['Pa8DuTWK>n[4=27MKE`D&tMo/-gfk3Um\S+rehqVaqq%*/8f5qImOQm"&(.N]%-eDsTKa-3EZ4nHDCUJu@t)`[6BT$m>*i.q>`nhBA*$?g[*7^J-VXP00M8[SgPZ0nIo8J+c9:\6d.FcM&1B`.fBb>S2fVR'FUq)n)N#N_MUibb2lg]*Hd8**q77uH-LUlo-oYWOG@YmG-WjFrI8:YE@L$q=?<G?g4W&V6rGJplODW+>!9]:c@OD3/p<5mB\VeJ;@]CNm:sQ/p;f(nZG1:s[C4IUBQD!8:tHV/`W;/3%Ua7C%!>XbmWpGQPD8u]p*9sPZoV50n!`pRda+ADL^cF4cLUgQXki'+_X(?E2Cq>A1FF!8!n58qo!,kseV249.X$\2Olo2m@TLbe`6D[m&#V_E$gaHq!EAN=V!^4lRD=(pdQ'\\/(biThQ\TS$unY>=M(`cNGS:-ogcJG_8q^n!E-5@XTK3AK_`5B[u)ZYZ<7d!-M^@IuLnb\*UTa"=d</d6<b[KY!-u3=3p9:76)pej4FWJR4[C\+/00D2J-Mnk2<`d4#XV*63N$em1*285?07K@Vp0KkiG9aKkP49"Di[]U$!2:Sdq7=t!*oY^c<d)R<%D%bQtcdj\OA"@/FCQ\@F`5HY;"N,,Pf64g<.E)nFZ%T?Pigh7.Zg`gfSd"[k!,ipZ1XGZK^2I.B5TSKPeE98BU&1+21q'+>N40^47d+<VZ638TeU*WKKN^bj`/#$-^4E/4J9]M&9IM.Ukebb<K2^7!(pe(+:DGVO,i;iL)E5Jhl<U.jL[B3OCodr_3<7)AB^(HWJUo\.ID`)'Nq&->;]LFi\lUe]It(P<Bf5^^e\B/e]5&j0'fLSDssi=:T+/3q6\KZ")`CYkIoH(S4!1:AF4#dmUR,p@8HeY)gT/gZ@QC3-_5F0`]Q!/rrOZ%F?Shd^CVAn^"ii&H%uF%!rtC[ubIn%r1j'`sEb<<@s=S,84-Lnn'(`8;/O2I;N*$GOMMr6jaNi[WuR8IqC/`nMYf@V];94k^;nk!EUa$1F>?%b]ZlOdFO^IOpSTKHaFJ?J<k^qF[!a7gmqn'#ERVJc'gNDb#$IX^jFeOG*qq(q19[2gDF&aEk+"%p"nWZHnp$EA'%ksq]M#jGP:V_/$3?@DGJMSZQk6j*($%!G/\285k0o#bUS?kmM:&G277luFArnoipC'e"RcME%L*ZG&3lgA5+7A+H5@4_Fb/(u.@ZP,i874Mdl^r!/M*.WH9K#Y5$XU!hJ69m9<OL*eZ<X2O@4j*D#WA;+2&BqbgRU!Hel@2PLer<@.S=P<+$(!Ch\W,n+C3&7.Ub@pTV`?XQQ:`lL=4A?,Y'lmF5fhED[F.(&XdI)oad`sCY-a(MfVRne_Ca_416a,;ROEmf:K)\FQ!CI*m9MWU(L#4+4i=[S+@-'9n3C)/paJ/L_!45f.$EPd\MDboL3@)f7'^NR5kP5)01SHC<ka7Tu`)j(6F]=(&aWOM!\N#g$g8/:Np`bB<:D[(61]7+uD?bt2d%U*,T1kVH0--Oi)g[F#u'@J4404Pg;.`K$ke^;+T"W/*X'^iGU'``GDk0(23)`2^qW@/r5FR-Me-7FdjNsPE:u8h*Sp%oqR%pD'SD6Ie34V4N\fp@e+@(j>^dl**F'#;:(]L7<_?7Z)<',o.G1)[,8M\%G,T_cA*cT*IZMq*j_rF_A^`f+f32sa^%"\3AP_^`'LkEqO4^&u=HFX]mUos=HO9Kt64=Cq,=Z>WL(E:$u8fCC:KK8o=R-V/c%lS]_2[4jD'J#bd<7DI\D*Z0LoAT+3;&<teGXT2)/+%eMtJ:6K=M5o2/_$roeqt*4X@/Z>,oIrs:JjftYN;8I@;9_O.H_[Fm=+==LV<AJY0a8f>Tcm4&&08kk$]GgL!\URL"&6hp4s68rIbWVTe>,Z2Ehi$._P"/J".D0ZC2]Rg:%fpH;]amgW*+Inpdk<nfQg^cC!oq<ZQ)ET*rc2Upk;eK%kt$a=^`'Om?1CSMA+]j'-&+_<TV%h,lAY!Ep:A2`QK]kn".[E$oJlq![OBe[ke3r];3*TsHXC6I;\Lp^oQC:%'u!`L\gssR##?,1=5O.8%Z,SBWgL5(":3X^48^[YVEFoZ3QLr^-.+ami1g\P-q)uE:e+)_VLf]g9Q*KaOppQ,_m#o%mG55/`ou8IGf*WWl3cUF@jC!p`6aFY'FAoBp@tu&?>k(qt'.cgGQM^(_+1VY>W;f'B"Ba4He'[mTh#d/?EJ3Pb*5nMBE4/o0C.I5/L]a!#@YX^"$VCS+)Ch!<EG5Gc++?QGuc4k/Q-F!M%'P#@(UC>/9Z]hADr!66GKC1CRE;50phTb?Npm&kceitVQMp0tZ%3,:B[HHZ^?rN]PRl4LTOs'J(I/Xe,gq7l\Q9]h\%'ZIp=sH>rTHh`u"k7e;'$LNELMJPb>Htc`Ni@)DkSG*1r+Oq'Q67EUj4mI5'nZ4@_QRmP/iO+fKVlt:3BCGT(@i).rc2?&3PRnu),O"eat>&E5]#H<9)uUMca\hts5SFCF,Ie7l(EZL(Nt>re!Me[OYMnHZ-"nMH>k2=X&aB(t"-WDVSS0dS_'g0gD&rm>>])#QXWo>gloS-B^7df^j0I`5hcu@[&ZPagrqkkXC`+nPC`ta\0mo1)=gJoOT[fDl>p0lZWJMZYHp^g`jZbrgV@kmU\r$aqSqn.ho/Uq4OTh;`c"QuMhq4;W?.b*c@?""Ib6s@2`.4-BN"s4eJs>jEfIO%=W:5cS0[=<dHVMB2jA6Q,R-[B@g\M4*76/5hZ-n18uZc%27$VI/T#;FF3cY\aj/[jLI)h.<T!jNa:Z't<\H1OSH9L@%b7,ghmYQeuAm]\)4@P"AATr.?sf%n.10;9`-(`68e(2dgO;ZROb9SBj&Bp9/7O8hPcRk3&r>F"KINT$loqRfT\8EChgrn%oLXQ15EJq:lP2/'j"B`]>Dq)-nUD?T;J:h2WLMLI-$a*o[S<3$X/S'jh].f[I.l"(C'`1\c&un*kiA&q]>of(Itom,bG"nhk!a,3d4n;d]'B(Jk@4It`g7NT9OCrNHDB\Mo0N!r1lZnq822q2nh,:pd_S(`jWSqEte4oC=3OsX4Zgd<E&ieeD4WKh[T]WP,%@5*K<tdeJk5Of`)+9K`ms!M-:TMQZ,pn7KfLDb;R<DgS3%]*5;-g,5U:3aUQ`%BA^@Vl1M5Fg%*+hWW^r'J.gk'8s6f%)S)f(HEA=%^aC6TBaPDp<Kd\J+TPQsbl3$Dtc+.G^=&HiNq]R_ZY=4STO^]=a?(_S_rY7@!d:']QN+<.4rR.FE<^`5b),%6)U_?AZM9kmg<Sn'_&V%;Im=ZAKU$_EgC=1]BaU>p_hQoA!8Gm>=(37fp5JH7I%N@=eNc7<KAA8YTR:Cg6pc_1F2Ge@"Gu9qRT*SFuVB^ht`qGcAe:3,%R9c"1(rdaPY(,EU2<"U2t!#j)C<J,cpn'QT(jkO+_MkmqL'7h/uAj]nk49K`i!e)V!O(](:6#1`BUOl3H.5!XuGuWHZ[iNh[S4tt2Qm2/?P<H^h#OmkqN,1j?.chM/t=a$-"T`0A4ooG?Z(H$^jHI,T5(DEBWH$.>M,qT&RF5s!U"-BH[e5Cp<*WOd-2.OrAXOMm1:)lBtMf(\)$/+I;:-HQa:Y<g4<5qMt2b.?o#BDd/5H=p2_+]Ie1+1OHnVF.rbsi>#>-JXU[g*Ope<NUVTm['nH0eWl4XE<ujtG'YqP^GT`bWNYk>f%5'-WbR_Y6\"6qLiIZ.\>o7U8PT6ef/630!*'o(91gf:WtBa>>K?DQto<"?"Iib[qEDgM"/th7V-]Iih"t+R]E\4_=T\1Oi7?R?lr^0Wq\@<R%jKc7S(o+Jl8Y4&qS2'lsprpl#esdt94UiV<n)ahCQ5+%$Sc,4Ii2l'1M+(G4s`NLntCGp1Ae3Nam<k.Cl)tff,!$='cG1LSULgiTX&/I!Be:dp<#Q%4e.]Cp(m\*Dj]UDc:,(<FHcfc:'KYHuU"plaZn+c2d"ln<-T"di7DS7"QUQ$a]),[.0n9@rLp9o5fqr++MGVLBDi_i(1LYf3:QFilI!hG)DK!K=TOe9K>)>j+PBY5^ZG<A1(0&VMV;56l&gJ<`FXXHK1m0RX]@(#fmWQP!Bt[bnXWTk@P/::k>n'blp#MRO03#GFdmm3)&YBo(2sY=#qM'B]I1ISFXI23_,dS8%!ZrcZISYqNRfC#^8,7'/\BjOA@4nsH>3OT$>*G#t!/XWBIsR='d*4pKn%_n;(5%#_c%95jIp;TOC;o]0rn2GA5*3pNe0)PAi<2`eoJJ)E\N+km0WY/W$M)\Ok2(jr!YU4Ik(1Rt%?X(/#O8`&3IB`GPB$qG.7s2rqb\PR8j3I7S]c+>q;^:>Ie5!j1O<U&EcP/<2Te/UZUN"`QS5Sg[lf1eB,k$pul&r5=pc"+$`46H=VYQ=PG=mST,m16Yo`SL6':VXr,+1Pl\%pF"7tJUP`SG6QM,8^$/SI5[>Omh!lXu7GU@;8%aUKHG@'AM38V"Wf3i:Mm^9fW-8r>_XlWJ%c7jJRG;O+)(#Tj%GL(<h3d[qM.)Q.H,Tfq"p.L:)!j\G<BI&"E9I]LHXSW^*J=R%q6ecn@U(&M9*n.glU$T2+^2jS5G;/jTAkGUm4^tP$&&1]MJ7/g(gE!.,nt.q@YYg!;1*B8CXHp*":h%$1AO!B_+?bLap`mODn7M`TfOdE_+9WgXV\>c(S1-O5J'&soWBD1g%3-PDbD'67)e^9^b0>$R-p$Ai<UkC;nmg>0b8qjHQ*pi%3iol(FP=$)f)P!o:NMC#Y2?I7W^/:4CS&]>ZD56Rkp`H>7qeEOOk_=[Q;E;jT=2CIi]Z:!JIb?>7>421bDcf8MnkefTCWiDUI8jo$0IK>;:H]2I"+nCqmJ3T3V@H_E9)W&H[I1VQ/Ksca)^%<:I*7Vg5TF(aViRT7g/r,-2/KaPb0I\?Y<`jA_,^Qe@(]C0F!OFsraE'E,o5>p=^L2]55l__>"V(aXo;+3ufbO%V=KWp1>:le$WKfD/Gs)FAn5r^$,%a/?C.LY!HdntiKaK9cJ8W!i!5hneC)rh>jfc.`F,)DB$<Uog)Z)FDKWbROP;ZZ@hf<SJPU78@N]uj70m`N[&cEUXsg(uFOKm,<oo>jPgg3P+qBt3fUsJ.>7h/@qY`id-brK?iH#hT+>,IaAO,,jZ#KDsH60n)1AUr4O.NIUD<LdHo*P!1;<jCnJ52cNt>^HGY+u9HRO_HL)in1:L((E\f\XX+\ZQa]26P`C8?Bj\G5J_168b@K$/lfY$4D$j\[L@oFS?iNEAH"YD(Tu,B>=V&0/kq9H2Kf)*<[lF"1QSS7b!n+Q-'_<^\4`PTUUj@c#`QiA$nLh?5,!F&7(-;U?[8#SA!(9KW2KT[h3,Xa=47Sc^fZ@UWkt==/&Sq\I1>Ht%O)n(D2T'/]aQie0j>icm#^Zb.&G_(*F`2LI@ASK]OmF`+bpgP7[\\T&b\"3sb,g/rj86BbGRGa%7"O(/;oG4K=8C9,m0..Ut)8DAH>Q^mKo4ZZA1)?M1'f<%nqJ1FVk%RM\6X'jGWQ#aAgu%.sfXRe``".StRnB3K@urV2[#++62.Gn>Q>8U4CGX)3p7@9lkF<L(^jk$BT"pOf$]m*eQsV(6VJ5Vs0/NrsVZqV>]jq0m2I:=-@ERYYXiJ4;#NeCh@WTRWGDOtY-$163E7F=QD/Y^BGIT6`)M(@I2F6CWU:@O1_gW)^u5/%i_@G2k&FDTIQp!#;@?!7!McrNmn<(N_QVXJX85j0)HOnsN"'^@sIY:/mac,K%%DG"@9D]Bl!;OWXkj8PMNkEd&oL;h='&YP=&n8`QkWoD3G/>F>V)jBSI[O9)4r>fguA)`od,p:kam6qO2U51Dl!5+<qiU\0(Hk#*&U#*3CR"a]BSa#i_05&AE@)k-qi]]r%(E'B$_^1^($YrZdAP9`_.MQ:9X`dQ,EF1f.S+TZW8>`#'=N:oa'!LGa"QE#iC1Rh",M/YUXYe^%MT/]d6u,.5,do8H(Q?P\uXN3[q&@bV1Vg-+CikZkWLMuqI?T[u62OJrh;"&2CM,he*!9_;K;:GBE.FV-V/+>L8lqj=:(Cm$F6(rO=ON-nJD#P0i_?sJa8h(q0DXL5jUBooZl6cMo"/ui=^K8_\seq-)ol,R@X@jE1Z[+kHV"l.i^ul!`(>hp*J3M-h)U1T-ec6u0^46[DE/n:)4e@P[*n59<%#=4r88[<,fMU67P5ja2*.N/suj1=q<@HBXpq#Zf;$!EJ+8L7.)oMCpGKB*UDYJ`P88"5:8)>Ku4lN5kX;g'a0InQ^j&&]Fis)^EF'XV,'t:.*RO80]-n255Sqe>ajJcnB,`P/\>`&A))P1)-lP)7Z"LIM"RQY!\guU_qQ\AmDq"2rXWfoO#.9(qD_HY&-S_-uEJSnkchsn\<T,@b"jZ?<?C:/rfPHq,[u^cE>)"LpV$h?^+';IG_1U5&amG9gXYruf+%@:+n^7ffa'h?r;M2_/ksc6=]6aN.Qki4+PUX->X\GItpbD'8`54r.20\3Ao<Q+3C,^['82uZ)eqGULq&[:gFJ"C]t?RiKp8o&_b;3d2[WKAh?o2XF.!+78MksC8;7`5(j9'oX=$]OAW)jbneeVdp$]ElMdjT=rd?oW.q)8.mU$joU,K]l\4`4D(4g0kNeMQUXF5euVe/o^-t+.%po>Eg8"1PUIJJ?G<e%!ZDXB&U;EZ-SEm_kP_+#a`LIspVZK2!m>PJmW[Y0%+J*8Z)*WC:X@rD%u+Xqlf:VopIRD"d)-S:P4pRuG5L`IP,rc248B!NGh<U5OaBUuZJ[bJAqfbmdHOQKoeM?!I[LT4K/j'NL&-huCWeu\N7XBLDQTR+^eCm82,AE/;Vh'(eZG?EK'I1lSiSdG3-fE8j>pb5bQkCK4SQ[J-cU:bo0!L*/)m-2E]q93I`-P1L<SHe@V9Ui]61Vl/,2"p2$M46!]a%hn37'>n=1aX+Eg*Z\J\T$;NfCSCBe`K@sfj0BHf)Kr0lI78`=Z3f1LM*a+"K4[qCF)pq+_k$A`_MN&[@%940mXRl80!q]Z8"ggJt))J=F&;?'D*D[eOrANfh;GS,Nn]b$\fbXUQ#sQf/:bC_oh.>($DbH9(O)[:fkihApnVG]h51\r\=2E27hJfZLZMd2m[Nfm3[[+1U-AN.eu"goV32.3D4F#[=IW([4j1+N@,VkB*#Bd<-EUacs#f]!'PS;6fpc#!g?A=%L[IReIHdb(XWK,LbYY0da/V\KJ04<PR=6](XgBk#R+RT<)[7ZkC%mN<]c@)MF29\,n8BnZbL0QBR!AgjiR\cAi:O\!<m<9">e-ao%9JHT0820`t1k`3[\`a^T83LG2P']8iUe?9m,cZ\'+QWgX:gfGls9GjuguC%Y=:d2GkF>$k<OcJ?<?K;9Rp`S#7Rnt\HX0L=LcL>ZY-e7m&0f7;Fs'VOcu?b:je]nIS!IHrRk0%:t&3IQGRIdbkc,VfPY(Jc_BS)H6u_HPbeYhC?MUlJiB6bAS_BB4%-D`E@H*6YR/;V7=O^,IMb7NP;'7(D;3]$Nh(PRagV3eHUFFJ\[3Rn<>15(U/\c#jQip:d,E_5/*lSar[WmX$#B^]7)(rgA.rsBI,ijf_&4)BD!s=ef-h`7F65#12B]=<S0bjGMQgSFu&ZLQ$gjqfP[@L@8@"^Om!c5*u'u43>Cn.H<.6Ir&\_qJqT6]QJDXqa`5@68;Ff^3&j1Hi7=9I1krWW<IoiB9NDZh_uRaa;;n&$5c_'SK?W6seS3G8+1]jhHT.SIV*7[[kN(am;=n61>U6s%fg`oo1ON#&"_uprKJ`$e5OcZEN%HSZ0(RR@'?kl.!^7k6X.K_$*Dod3[reRQ^A.pp+LPBTW"5pV%&6RsSKEBEL9]pJ\a3#>BG[?&+sT96c,3qp%9"u#5+XF<ocg&]hkpQWe-5Eu16/3qSJG,U0.aH=r#haa;mbW9T,KR4X?_f4`anMJVH.a&!DCiQ_`Wk3-!'AgUhZSNI2M?cZ1^FJ!)aO(0=l'P*;E\MAP^5?@@`]UGM:]rfLpFBh`:SDX%1oM;k?jf'F&>CK2eD]8>dbeeRI%P^poYN)7/douoEg$7s8>50!%tSfh\5jP(=4t"%&.]7p'3fqk'pcDZdaNBRBJHI6N!J@pM8dh*F'Yr<m/Y=*n)6]]`Ct"(.DM^63c[m&b,$(-a["EtJF.[+$8LR5h,@9Z7]TeqrM$r&ldDc(K<j))C[4qTB>+f5#40Ussa7=0J';g:!A"SWm/L@\:L&86$E'9fUI,61FTaNCTj7[0^;(aEZ5oEAu.,kpR&c\<o^_cBj>"'D.4C\q3PLIPndXmu8\>"./;g&3IE][IH*1$_at2bC2/rGkC!Do@K8W7%VYcARf(p*quk:QJu'<C&u6AD<WS_7?9V'1l]Pi<,OmnIZ;kP_NqgtQh5"ZX@a]Q#$J0@dVjIDo,eb6t#fNUK`$*#2]<a@^G&I-j^*MH/uU\h+N]n^sO&<UD>X=umng`DW]2BpXio9;A?i8hU@jiq=sg\?iZjI;8Hf(n*=%Kk3qi][0!#Cb\t28FG/J:0\>p4*TP.eWW3-@r6!KZ2!d9SBrcS!X:&.3Y5XJK/!*:XQF/ESd.u^'SQg%^Cgk*N^g3*Nn_E(KOZBX<rOeJ8\nRrH.6(AV2s!Yge#Ni`'Ch8JUMd&PNgrSnQMY-Hnt9Wmk`Mq_O``kCHlYT,'gtaP8UH(,@A2hLa-l%knP`O95&N<qu6'!cc=/R9W0BLb.h'rO<:Vl0+.A.!/\XF+U.h'Xfa&h]ptf.f.g[\0p:S78`K$38UG`.'[&X=u%$bqX7\(!maBBcbSfu?5(NEI.$W2SZ4ti=Q`r$@3P1n\/K/l/2IJMiEiu5b%IG\S1V8$"]-VP<utSL)P:'tVrm\k<k3MT5%p@gDqT$TLR8/NodC>I.MQ&2Y.gk"P"0L'\k`%^AGY>MM]S]#i^oQ&O7:F>R1Rlr`l^X_eTl!bphT4PEPm#][BGGgJ45:YnO@4/__AX+M8:+C;E;iJ5Ce:@nJltfLe?buQmuMJ0#H&n$+J%^qRt"%O@-_+gt$TPut2H]T2`)gH.D*AN;K\VD_0+gPX%MA3GUu%^Y3E7<7pcK<S,S?Q;3XHE?YeeKq\^$\UA/=s)O*JEY.*[tD?Akku)qCjfeU<S'B'WuM)Z[V:;25K+ikKaB"`;O=tp@o'.u@2;5'P*?2U`D`4.N-_\U+0/AAfrSJl'cK@Zr]=&^!LZ/WVVZu#i(_a4(^bJh&UcE9b<2)SeNhN-"DLeuO$WnHF5P=r@^pI2Ln4lF_G/j"Q8d)1VuWr]V]r.gg2J:$0b.gN^%S0G#0pkKB[)E6<<L<)@h>Wrljbhrm`<UK=N9%fuVQ+k@H$NJ4H0I7)>jPe45P`KDH+gqU'=p%^e9LROr>a=boeSL>!9l.m?LVU4?$Ld\!%.4jQ4=6H]C^OCc^T"i>HM=E9O[t=o.T-HIK#><c/E;3m0%\`dToAcDD[lTQ9*O\bh4-_Ql$N`ljtOGRo?i?-`R77O_KZ#WE%rWI`f*r!9+n(mIN0B49=R)cG^lIn&IeU+eIM.+-dp*\33n+Lub$pa5GJ^FWH1(oWZPiQ%b9tVsO2Iqa9M<<9Y'/C<-C;#,/UZ[[/0atG!`<lJWp8n:PF=YqV_1X[2eU+/eTUa/S2b)c!$+=#Zeg").bu(jI7PdB(-"#A?;uf-SOZ:Ta#7[7P`4Bifk01*-3;_qhAOE)s$ENk#`<pEmIWgep+0&VMDU!.ho3BrKL8>IT+rMY_dr#fb>jLj)Wf`$Y"USImCWXAH^iEB'8tn2UTCbFNmN?CY!aA:Tr$HW7ui+&E_1%/r#QI.=%6PQ.L;\)<C=qfWH#rF@pg=e8*!b_Uj^(%$Gk<04ZGECOAp?NL*&t>m<^2%^nfl7i&'0<K<laX)fVbP._q'<\"`CuqRr>UR3S&]G:p:^9F9CKB\'`J[)mB.Kc6WAKP\I!.dQq;-8:iIK0au4^UK;in!e'$h32*(MJL!bBt>G(r3Ge)S.<!Z'2;JDE2q:*:Lae)\$jS0/3b=`]npd9f=NKRt8(:qa^V$0D8SR-)ShJenlh7ncGurlmjHQf.5^i4@BDgGYIA8`?l6eU:#,KJ!5dga'ABh3b/c20A)Z&N$D%2-toT#D:_^N2a3pa%2[T$qs@1\*)<C!>p$"q48+pK!T7;_hbRt+)6E&<S$o_5[>#bg0JFM@B'<V%nOL_5%a9[QFg"VtnD>K]hI/)f(>5W-.9*!3;u!4?aFIL3_V6VIrRT;*aB-9+n]!o?%eS<<_e![1@K^P%KW;[Q1"&R'Y<J==>euR@-n+:Fs&Z[NSs^@)Du,Kj/h2_:YqQ7.F!QgUJ#QPi^SkoT?=X@iqP]eQ[e&<#'E=OPB.n%?/GP;%l-QW3.G_0/)uW4F^YG`QQj_RJ2Wh]734Kgs/r/Hj_E$8,'5_/e\\^(DJ/bSg`pZbr\r<aoo"[Rj).q,<5FB\2O!;U]s;aGDMr85#DLMar5KHE=e4#/Jq6i\)EFJe3Xdi6m'DUuQS<!l-9[)6=V2i*BP(%50KA#([K@:/i4,otEs-Ke&`__?=bp-bpBJmKPDi!,O]$qj>k-*$O1_QZ-"`/Z[V65.T!F"T`WYn_"P[(5DSrg%k>JT\E>uaBhD44\!P5Aq\aRmu6tbgp8p&d'Hp@itjTp9FK;LZf=#&_6")u1Onjte?^$WB1GJ$6_G[Jgo6UDeMAN/D+)Yn*jS`X8@1:Y:rAr2g!l>nfia$Po]N/m/%7rYrqr<o\<"@jl2N7L,c#PN<D?d5li=?D.Z.,#8gmcE`7*cL>FL=h6R9>Q@?+2JF?VO\WtnQtU'A#?h3lBKN`I3]`4kWF%kE$E4JXBF+_:*#4Yj.Mpg;BP/*UE)0<Jg2[]72an+Z1$c6p]VGDYdF*P$*GIEU%C-/*K.tVGjD@LmIZ^5!SKQ]nP"Ii%pX!b@;HtWg[t<Dr9rLkP^+t&GQV"pO6VD&GY!R3)@BWWnSF<O<)7+>qpj4o![t<fmsqsNEb;4"dUd]h6'SLlQlMej$V!T3)(VLf=f&NZ!)#XFIr.A0_tr4?U1ZO^g>b7.ZrH!#Z0.=b&U`gk.hW3G#q;qj&RS!nJNI^I$cN\(T**OZ=f\3T9b4bVjDA[R0Emc^J57rA'Ii,RVj*WM6#tpQ9*E'p0neShKG7jlQ+T7OKAroIc'`e%-7NQ&b'@.21B9DV.Hpak(K69n<bebucNN+61HS<'`Kd,nMJC)*QB3m"')^j3WmNV6f%,nr)KL@1.]1fsA&APiD4k$)$^O75qcqi!6ro=*(isrOD]U9=P@@B)Z<)/]%g/FS!s"LAm56b/<trRLdBq"sA'QtJdK>&@+=jXKJU/;$YYtX!c0FnblW9ELd6]m`0^'+(&s!7aQ@HU"d@eV8npW>*"s;=/'e/M1c8D_ibr-tOF^'TGm\'JoqN3sKWHdI'L"_eT\5!_`t^gnd@VV+Ui3OLJ<n,Ike\pB[ifAj(KCO!3XEW#ra`l1Yi?>Bn:=e<%h\dW`$*)&jtGg>OZLqjZqiPIGe),Z5_;"aeVKPms0j&3K.=)'n*j_$nTBs+^7teI7'LVWmp$$<!4\Z_YfqG*[(!T&=5jM;?DC(c%_C*%jMn$RIEeU78(>6!G^?'&jWVBOX>T#THFrj\/U)m<HTaRJ&jV_N@dg\gXXe93Bc^2WPpcS`L;2J)fDT5Hui?$cR?d)g7&!FdVd_,tPZ=V9*cLU#:f>*>+Kd8!CBj]FD=sr=>(m#G-_C[Vi*1o9cJgQCoMG"qa/rQV7V80Fom`R]Bj/gt74+%Nc4>_S7A"fJBoi+S&kprKoj?U$6gk)(HrsZd/$>3nu)a(9_FB,Kg=dAOh(5"Cpsnj$9&'_]AQ*<,G1_H2.u%H3CV(Brqd4r2WsG-_h]F.)d`9K-ip6:Zf'k5"F;.i$@`P4`/O3Wn92=+=p+g^Ha<q,,aNq/nYIE%"l-`<5d[ZP(5s;'fGZI[-ZI6<PMoK[^qeTH5.=8p357@ZMbfEj6GoRk5;<.W#P[uBN]&=3N*H>>U&5TVLhJ(FFTKKRsT&53:tOmCi2NK#HNJTCS!P@,Z=><m7pgeZj%s2t['US`bfe":+]q@NW*k2X`kV,_d5=[3*O%2]Xd1`G7>q^XDs7#RpJ7;)*2!dq/=SA@<5<4n=.P^#M]mf<Q4\602?7uYl!MH0]^J0lD(I<)Rh(Ipa!D+*KXA\l';'>Tfp@WOln'd^)iC[\=#%lG>G%]I)tf`+!VmTG#r"Pg9sJIBnHRO&Mrp']nbQLa#q:N*Lbu.<G&-Q4.0uPMP1!APdlF7F1$M3J<eI:?q,g+i+S7qbF%'=6mS2cm4L7UX@XfqA(\DB%t,jo@'04m/gAX*gMgS5)<mIp.]J`N)%#cB8IaWjA_;%V2J_#Kt:59iVD2T,<As2Ri4[E$'KOgp#/gpP@(jkm1ji6gS2H=7a>Xdro5pPeWUMhq&k:SscVQSJ`ic;uH['MPd,ClV]tS[1E`09HD&YrUC@`c-2U?>\6R;O)"C58s4`XBIQ"PPjCTR/\]hhb$R0#^o\.!#n-El-MT``LmA4Hbbkbu=\"g>b(cip_3=%<'?GH)c[^+OsOC8BCVWoi#/C#6mRiu[P5!L)QUa[^7Z/`e!/3h@Tp9E;E*?NM*PA]Z^Z42"M$q39HborTL;%%IcXW4t[&*%gi]*'GnV5A7Dr-gWblpUtHN]q2_G;Kq`7Ah58NBUP"!s@4dj$$&&1;=[1+E:k*$o9?jTbb;m_D>Q)iXU2#*0Un$KU%pM,=M54A:P,Z#XJtMb^SSK&mq!U`1l)65i_AZB*eEQmn]/,:)_j\E2Qop>dS)\:BJF>clF?:B#ls.`'EN.<UD%?m+EG+dMp>3)[+,(Y%&R5>I5*iWX8DnW'4kl5-RCA&pT-h0?8(+1fHM1kU'QmH>r\Gd%9m4h>Sm_[_5_H,0`pEF.@'%4T8[Qa%pXpZGO]k&1T]K!aSgJcNM^fO[&mnXD[0,t8t6VFBRl^lQJY,HZ2SacghgQ1AB[Rd9*Z5<#H;:\Sr#GmE3>M9;LPrFRFT=k<>.E(@;Y.F30m^o?Ub#<qPKYd_Wj[gAh=3G=gLCaiL/'iV,>lE`TVX^n;tHHE41Z+Y7`l,APn5(>082$1]Y>^,`"IQ^%TUU!Pn\.5.(orJD\m#5psu^1,2BK0BqYUHVB[bbe(6JNOp]UIrl`](Xs;3*+)A.R,AYY6Dm^,"Zgpu(AI[LKp$^S)6<%fdR=#7j]Pfj<^[SZ;PF7o<7WD<Id3XhTPjmu49]1(*%e,;&1L`#L^).<g#/gkO/!FsDU@+@OBq\o>q(`^BG-Q"@#k?6&/H43!+8%j/Wr^]?6"B,L=T8IKG;=VqZNX$=c]YX?.smhIPagAH7pc@ZW[H\WZWaggpWnZ2XuI`1m,8c3,auMkTQ?Q[_N)B(I'$O2B'A\<WVf_-gYWW^dtt(4JZ_t4ZY%KU`=5W0`4[kWN;9`8b+@'r/tJUGdY(.QFnB`Y^dOYStpQDTmAR,MApS@C`g8d,%iac2Cpf@XD5tJp&V%:5O;E@[248]4@7FPreA"88CBceVW(qW41""DRt*:..r/AKPQK7d%L&5dVg'7HAneG<-@raR(7L4SAPFCIb%k/%T>1Ee4uZ(HtFncV5nm_O[EEGcaFncV5%9cLoXT\#jFncV5ni)O`E$'70F:8*^^7"okq7CNnDL@(H%e=%F`OaBf'F4X7j"$6L=Y`h4%eF%%UT3(N0;)A1SS(MO==Y#p%KF%%d_u297M2mujZ;^]%HP]fioDq"oNn+V%KF%%)OXuAL;ot+jZ;^]%;2]E.aYKJoVR#O%`%%%E`Y36ZiLEk%KF%%X:M@)U)2nKjZ;^]%`J]m*_7hXo\;P)%`%%%X1@eHL?GYW%!F%%_(_>e]SR1Fj9t^3%3BFrL'Z][26m/t%e%Aq`d`LsnmGJ+28_W4@.u3P;B(o5%,+%nM.!ATWEEi^<qV4EM.AiG!CC:Kj9t^3%H^Frrf/1g2#P/s%[T%@A)&;/gMiZFG]./1R&Zp*VG(2-HTK,^%%u%TL%7i$ZeMjsF:8*^lF9S`>9PXWg`hFT%h3%Fd-&W-42\J?jY2c(CkWeJ!5]S!*qPcH\Km2bFMgcX/J.uQ0r;.gV[DM44[&:oePF@W^hR`Codm"n:JSf&/o$"-4cZde$H$kD]IO3b[St:U-eft'poED"]\aW]""nSK-pWU5cT#e=\Vs5<qL0Z2MN/.TqcsZs"&QM_T]<Ua#?0O.o)G=uiPO)k9K?2%k/+!9]IIB-t8=qggWL[.S90D8&>A"W^M[TO+[-%i4,V'a5>":]7E,Xf'mhs1%KF%%XL3S8*R$Q*jZ;^]%27)XqodDRo&;F$%KF%%"a8'shc$(ZjZ;^]%N.]Lh8_q.o5hS&%!F%%+GUin@mgcgj9t^3%)sFr_)M$:jZ;^]%cI]mH[=BJoa6Eq%!F%%XWb#]6<%8&jZ;^]%f#]ET^I_LooiVd%!F%%,?`Y\!d/Jrj9t^3%T`%b_9-[[jZ;^]%'1]S;G3fEoU]k2%KF%%Bpb^'H'0a,jZ;^]%K:)Xk0pF_o,f](%KF%%>F\7V`S2e8j9t^3%]-Fr>J`O32k=WZ%I0'd)AB]8@8q^`V%F_B3jA($MY'=2]?[;#i$9!r(^7o,Mg*UmPF+j@iHi(YHp#-0:);(l<9;_X.*eCQ=QVcn2hEcR%-cp=P[>G(%:%%%rIY;k%$g%%_BO[[hLZ-[%4P%%2Pb@#NtR&n%mI%T'h7=40bq+UFncV5%(pfWm,O*1`3N1KL"01Gdfl(B%!F%%Xu,#5@Dg`<jZ;^]%qt)X$Ghj"oT#mX%!F%%m=lqf3m<HOjZ;^]%)A]LK"I"Eo+[u4%<%%%+F(Fa+%2(?%p%%%JaIq2%KF%%EdL\'L9[*qjZ;^]%jn]L/j9!Po@oEG%!F%%tn4c"p43ZTjZ;^]%*,)X!)$1nofnJ;%!F%%rqWZl3'n-U2hEcR%NF"qE`8oN%&F%%:&C<8!dLQTJakt<%hj%TXYrCVcjTOVF:8*^l<OSY>q:?El+ONs%Xj%T@'Z8$R8kVTF:8*^^`+c#>:D/?bMa3K%O/%T>TMsTCCJGPF:8*^^WR*X8m2G2@mK!0%Mg%`'YSXI#igU!f6cbV2NSIg%JV<"^"-ajF:8*^^ao6p>Sog$6J/hu%dl%M$h_"2.fI=5Qe$iP#]$6K;4^<]j9t^3%F]5e+ei0<jZ;^]%%V]L<sV7bob)qi%e%%%DW*cQ`TYQS-'Ej;0dX"Ut+]E'%H'%FB`dV&5k\_:`J.Tm`n[07Sj6X#llDrs,SmFn;_t64dLA;jI@=tIWXd1^b/`\b/C/,sPKs]=D:r0:)Zq6`c3X2Bucf/I8>hes2RI2;+u];ai@_gf&2&rjTuAB22ihqajZ;^]%f))XI"Z>94<1?I%.F%%Z[e>J>P(DY%KF%%XQe]rt[-'N2B`I6%8AC=:BC3a[:E6OIYuH4%.F%%flq`?EYHjG%KF%%IDljIeB1+-jZ;^]%Ng)X-+@#:osM2p%!F%%s9("$,>-lnjZ;^]%U-]mR^-?UoEc9B%,`%%bb1t5rk="J%KF%%IifA2[7ooYjZ;^]%it)>=o'D`oB&@2%T`%%`5R!X`3N1K`&M(BBSsj\%!F%%7j1ugn/Z2QjZ;^]%rU]fn!J#Xo)`)S%F`%%2&pIf2G)c(%VLu\2-7c=%8JuCMcBXC%GA%T1rakL0U+P.F:8*^l0OSY>KL?h+?8fT%Ru%T>gEG,Si"@IFncV5%GK2SfSi?mF:8*^^MCj3GXHLG/84WV%Qj%T!Bu,E0pFA&F:8*^l),S0>Zg>XIe<^C%RP%%L;O]*4BT/Q%'Z%g,4$?YETS%32-7c=%"\<'c^6V!%*u%T>k\2rEo7P,F:8*^l.bX<^^7o050g/4%K/%nqdr)k`M9Gao.bOij?sPi%Du%Tk9'dSU,G$LF:8*^^XNcQ>6@B=HnRQH%&g%%mYntFGm-K9%.L%3Vs3Mn%WF%%lp7Mq24aI'%T%HKLPs//jZ;^]%b@)_G#)Dko"*)^%!F%%Q"^8k8o?m]2NSIg%fs[8THC(5,uMO.3pMb&@,ZT'+%+8a%KF%%bD.1*WkJeE2ooI<%q`Vg_$Z1SC2ms\%Uj%TE%-up"H@k6F:8*^l,J9.>)L?%j?bg@%`(%`F:8*^^7mGQ4FHr"HH\Kq%m(%gOpHe!%DI%T*R.!mQ3;\s3pu$7C%E\rXVdLoZT%EGXbEJD'"a5FjZ;^]%KT]Lfdi80o5I>B%<%%%X6gZ&mMH"d%KF%%E#tBnm>5"hjZ;^]%em]_PnV3\oDmaE%KF%%+`Y$-LR$%PjZ;^]%7`]L4@eT)o$_d'%_`%%!i!&g;D4$0jZ;^]%>+]LlsHiQotm0d%!F%%bB%21PL/njjZ;^]%ZS)X>tZL14=QR1%.F%%+#NMUZH)ul%KF%%X*VSe@B._42;6If%Ui,j`K2T9hNW.QF:8*^^bA(J>DZ_3%4BLm%+)%g'B/iIjZ;^]%5l]f<U8Nuo0d$&%KF%%E,h\:h%U#gjZ;^]%46)riW"pao*&aZ%KF%%+kB0I6T;pcjZ;^]%N/)XIp<>N4.kYK%!F%%>3uqdNqiI#jZ;^]%R;]f5+^Alo7Z4,%!F%%@A3QuXUs,h2NSIg%O#b@=H^RqFncV5%_\LZL7V-uF:8*^l_:osecEf4U(LQ8%Lj%T!jpQ4jZ;^]%%_]+Rub*NoOXm!%a%%%..e'KhLZ-[%@G%3><lL9o-&m%%d[%Tg@X7>JZq2DFncV5!r!K@$`jjQF:8*^lV<ma>&PQ](Whl7%@G%3E/9(B4&<tg%oj%T)._DEZ0VA"FncV5%<f+8f)-d>FncV5%V`+N>)mW!`3N1K#c=K)5k1&&%LF%%b9B'8M^Gq.(eSA>Z'b$XqSQ@g]CP_<95*#50>gQ[_6t7EsEnikAK\32F]g/uq`f"P8'N1nC@,p=hrO:'8[a*-<s/LhD2Wn06tjkf4u3cfe'SbPHq6M5-CLZs$,NX]UNa#CS*"O&jZ;^]%bt)_]R!m8o,9Wn%KF%%TLa.?P@"sL2ooI<%fqi+pdA$TKEThg%Xr%ngWE.C%!F%%6Id,B]R4iij9t^3%dY%'9YkWFjZ;^]%#r)EO$G:So'<71%sF%%=ft:cN?#r;>gr9pEqm?Vj@I^r%(`%'re%1!mZ=O1FT#@tm(W%,:iAlUj9t^3%'JFrLf]hMjZ;^]%+s)7]P`7,o_F_4%`%%%EQr(=r8As:%=`%%^-\5.pM(ItjZ;^]%NQ]SciD\'osgrb%!F%%$s[qUNt9O92U(IQ%q8MlLAS??SQ*A/%]%%%(Fp@"l@5BF%!F%%$R1j5kSCdJjZ;^]%([]LT8i#Fo5G)_%!F%%)c:#K]7_O72NSIg%Z!A-Kus8cTd^UGNq/Ckn&1pj>P"J[lB#HN1K:`NWF6)[=>T_VF:8*^^MgWNU,N2[B/TdP%4P%%m6EZ]4@'O(%F[%T>E0BrH=;d&F:8*^l"S@$LS#3?uRS^B%p/%T>LBRM>)de'gbL2+83024QI(lQMm:XdAbXJ/%!F%%FIa#c:nd2fj9t^3%kC%b>r6i92U(IQ%S/b9;U-U%)HF$O%KF%%Qh/)!o^%%HjZ;^]%"H)>n]Ac]o3<<k%K`%%uVgN.:%5B[0H"IlE^L5q)G>O;H^jHGF:8*^l]?mZ>+rmC;6Yo5%&4%n*dm&nHG+'/%.F%%$`t2[>RPe&%`%%%rGtGQLg^FB%KF%%ca$BlXX658jZ;^]%BK]fC^aSloejL6%`%%%+72M'r=6s[%!F%%MD#N/kX2h<jZ;^]%X$]L2mnp4o2?Ol%k%%%X*=&ugLt%P%q%%%1tAfsl0Yu#O?gdKOp,#]2EF"n!%1t2i?>j>#O?e<%lu%Tb`]8`4kOqRF:8*^^)iB->RrZ?khqA#%jG%3+5s!@hmh-[%O/%T>>nK-_]DHkF:8*^^LU(7>+Sf@%tM&S%sP%%m6P=--274H%4P%%L'NRM28!&Ka7+3h%I:%T-9,D[K-<Fen]t\4iJ=QO$-;kLsV_g`t+=H`uaG)Xa-$:\jZ;^]%&A]f/C>Yhoa/[G%!F%%+A=<YND6S@jZ;^]%r:)r7UINVo,mGR%KF%%X'J39"9oM(j9t^3%p@5e_)M$:2NSIg%AsiPB2"/1`g$]"NZPCPjZ;^]%H;)E7bHn4o*Z7>%KF%%Q;=f1/M4sLjZ;^]%i^]fPV7)$o2I%f%b`%%@KXZ_g1)QE%N-b.%Zu%FmE%u=jZ;^]%ah)X#$>/l45\?_%.F%%2oVZ+X6/]p%`%%%E>$Th23O8O%KF%%X'3SK.?0W;2U(IQ%i0)[hkGsH<H(f6%`%%%+^C0bLAa?I%)F%%#rQ_-%!F%%/UKf:(C>pJjZ;^]%46)X3rM*aoeNLa%!F%%UFTktKpk3ajZ;^]%45]S0"j+ZoTt<j%\F%%'HZNB/6>2W+=#1J^k5O$\(,[J&kV$?%CI%T1'#YplrT]'`g$]"1f3.MjZ;^]%7Y)X24f[fodH$Q%KF%%QDo87q[7&l2jQ/J%+A:KD+F#"Z@UF_[>@luMPAk3F:8*^lAVU"2#9(NOQ=LQ%1I%F2H&'gm#99(a4Ih<%h*%FN4Tc^q8kKMf3($i!u8S^[9ET5%KF%%_3V.WTCY-YjZ;^]%I5)>367-Co[,Ca%!F%%7kVG%)IMq\2I5/u%2gO?tmcN/*2:NG0L#\\3^h"V%$<%n-;rcOjZ;^]%BY)>04@4Zoc=<"%.F%%Ect3bLTV?P%KF%%g/oTJiAi9/jZ;^]%%")r9nRtHoZ&0$%KF%%c)E)mb4q@bjZ;^]%Nm)7u2R)LopD)C%]%%%jZ;^]%(#)$^[HGeoi+)5%!F%%7i#1"B<fP/jZ;^]%)A]Lk#a01oal08%<%%%ZALXP$#.#'%!F%%>Pub@6V]Zdj9t^3%<M5Kt9JjI2B`I6%9q3(U):`8gnVnI9kbJJ%!F%%bR$#n96:c:jZ;^]%<,]LmCA#boA[m=%KF%%Q/d8)D"c>*j9t^3%Z$FXr^r@6j9t^3%eqFrEGV>>24aI'%(:<>o#U;H2G)c(%uP3Kj9t^3%NY%AZ2#7EjZ;^]%-f]L,aCkOol*qu%KF%%7N'1Cm_8W,jZ;^]%C2)XK^,"foW07T%<%%%EbT$!fR]7Z%`%%%$l4A;ZCB[%%>F%%ogEE>IS_MDF:8*^l%gm">P&48:Kie/%5I%TGQSXf)EAe]F:8*^^SBceWUHDm<_e0.%S*%%KAd8mFncV5!@j8XL.5K=F:8*^^G;4ZjSa`GFGa.:%9G%39K#Ech@O=E%.k%3k4*A#%u[%T]f`H'qAGNaFncV5n4UpP+[Z02F:8*^^3,/J%dJgB*$fg9%Cn%`KS\32iNmCa.3s8X)GY-Il^Ls*:&3?KHZt"1=cCQ/EKe=X7QpeLB='"hQ=\rN>ElYC+L-eb6(mN1CKrh'7n.4$tuj/^T=#:V&1"I)Ro>RFORO'LF_'gh9iDV=%![%TKjYaJES*+\F:8*^l;DSt>\W+<jsIA@%O/%T>SE*'ZY#+@%,d88s$*:[FncV5l2gR6k%XJC`M9Ga(F*I-',7_"%'/%T>ij9L)/s@PF:8*^^R94+*p?EkA`bPN%Yu%TaKMY-!$WkXFncV5I(eM.U6`/3MOKj(gF+G)RqPYaGV-i(1C9k3DFX$4%KF%%>E!7MmQ>^UjZ;^]%B@)X^i+]moNMV:%!F%%7*I"o-X5WXjZ;^]%HP]fm/ii@434s=%KF%%Q/"NMhiJO!jZ;^]%Ka)70?O#Bogt]=%KF%%n@bW@q_Lou2hEcR%fpOe4`OOq%!F%%X7J'3%?7cU2NSIg%V)'ei28kuFncV5!Wkl1S7+bGFncV5%5!+iEt7T8Qb2q@5Y=tOZMIjJ(UcaoTZ*Ugi^fs,8U$k_!RBUN*C%uCZhU$-unL)uUWeQsh3ajAigi5qN@;gRrQf03%CI3q,T!puiZl.tK?J)(2+ggaB;RH!":'TtN<Um)TZPfgVmMc6F:8*^^B>cg>,Yq8"r!Bf%$g%%+@aF&N9=V/%W:%TnI!)&p28P<FncV5!]'1NX?iO,F:8*^^Xt(b>e7kiER9HW%EA%T8u7PGc)dO5gbL2+T-bKtif:*m,o2A+]HN]`%g`%%7\GNTQ\>IE%t[%T&NoAIS6YV7FncV5%2o2i>iEm"FncV5n7[iL+7:UA`M9Ga@Vhp=g!_Io%!G%3+Z+M+4aQ^Q%C/%T>BM=9L?KkSFncV5!jS8SfSi?mF:8*^l=K9=>-$juCt1Z7%RF%3D.rEA%KF%%h)^o^hO/C>2jQ/J%F\F+)lf-DaX]^g(<c<opEFgoF:8*^^b#In>KF6.ZV_HI%GP%%+o!Fgoc7(d%s9%gA5C'f>dorqF:8*^la59j>?RI]VJFfV%A/%T>6ttoXo0]_FncV5%;bLAEi`3WF:8*^^qHj;U-4.:qMIkI%0g%%_=tE_NSD&n%mG%3_*Q:8-+0s2%Sg%%+O:MeNZge>%F[%T@m"<"mV[]LF:8*^l1r$(b6*;!X6XsN%)g%%+?6\c4N\uB%nT%n'r;ei`M9Ga51<1-A`bPN%d/%TmJ*_,6Wkk)F:8*^^@4c/>*@WF6,tBu%^G%3_&C$#Nm/V/%EG%3t>__9-ZeZb%R(%`kTVRL2NSIg%1SHe)7O5KF:8*^^_LcZ>i?!frR8KU%dG%3OpJ,NgMTbWl7g",%KF%%g)Ru4!K]]o24aI'%]UH8,i5iWj9t^3%]mFr_QL:%j9t^3%E\FXZ/P>4jZ;^]%S>)XgF+dnoA?[k%B`%%Sb`[fbYII"elO1/6YLJi%SH0TuH1uaq2V-3ou[!%tX>>#VNWsFIK)19G;RJZl4CRCK<[@P(<2<k@lRSuf%=R^RWHf%Er1:AH_ZYQAS=J3!N+[Vo['39UX+sHT%14mc/U<fRCN1G==s%&m,F^oH2V?Wq>.?)\\t4O&2O2Sj9t^3%jf%'X$YV%jZ;^]%AM]m+>ONsoJ"N-%KF%%DR&%X.?)\`jZ;^]%:#)7Hh)J3oQ+$P%KF%%NZ88QPVo8S2ooI<%=0C?u$l@KB1sZT%2F%T/J@03nN+PiF:8*^l78aX#4Ou0XPC4d%?P%%>Kj#r-+id^%(I%TnHh3qQd_B``g$]"i`R>`jZ;^]%#e)_lqkCVoZ&0$%!F%%$*;EROlN!&jZ;^]%4h]9:q,0;o3*]6%P`%%jZ;^]%Mt)X:B<j+o?d]S%`%%%$^@H0mu9"#%KF%%F,^N)=fYA,2!DI&%/$n!Ii+a3#S<ifjZ;^]%P\]2MTKpSo=C;N%"`%%`JgBP`M9GaH1^B0h2S]q%i/%T>'1o<d`Y^%F:8*^^q0e>*[UEV%ZF<i%7/%TX[SWL\#_8YMOKj(i%(R-!a7jn<884Wp8pg+j1g(q%`%%%fGc0)E=<ue%KF%%^LE/e]""97jZ;^]%L,)EL0V:poYAG>%!F%%1"6"@7oa`32ooI<%`*,g-f)#go-&m%%u[%TKreuWaLTUq,[b9m"tegX`o5^dO<@:dFncV5!4PR_t^Gj@FncV5nEfO/XHi5dF:8*^^)Yc2>Pn8&$`U'K%j+%gc?=g&$Xmb/<7EIS%F[%T>0]KlM*@,rF:8*^^`>oqgR6,4.dipA%-I%T_5P!VJ(XTi"YF^kjZ;^]%r\)r3RjeCo\9;F%KF%%$l/[ohI1m/jZ;^]%!H]+sVmn^oa$J4%VF%%e8.J7Df]:92U(IQ%u5)F*jnN4H\Lf>%L`%%3kbh25WATZiPI8T%KF%%E,C;iT)0:DjZ;^]%4F)>4UZ8po9h/\%<%%%E5#$;9HTio%!F%%8cTC`P@PRpjZ;^]%JO]Lu2h$[ot9Z+%KF%%EUf7#9n3`djZ;^]%"3]LAI70lo5G)_%KF%%7W0g*$2;^TjZ;^]%gm)Xb4$"1o.>S<%!F%%d^[WgK0Q)52(nIK%'i)9`s'e'C%2I$S?Mg*F:8*^l_Qm6>dZU%`&7tf%LG%3t0RE<NtR&n%=I%T]1a$QG(<%:F:8*^ljYS4>iuDWJoKEV%j+%,nrW>f%FONNpa-LT%_F%%K;*?^_^Las%.F%%E`Y36ZHLEk%.F%%tHA+Zt[1'^%!F%%7.bu3jje3YjZ;^]%ah)XIM2>Uo?C37%`%%%+k6k:m'c]b%!F%%k20AEC7gS&jZ;^]%Uq]_-f$M,oRlGn%KF%%*a6=C_k2q)jZ;^]%P:)XKc:a!opW>W%<%%%X15D&r(b8H%!F%%(gRk"NDb*)jZ;^]%u+]_P`^EIo6iQ*%.F%%+^,U0m`3ad%`%%%9`bAX2i=8G%/%%%D!B_f&2'Yh%.`%3:Q[O2-bTBVFncV5nII5C+7G;hgbL2+`@!A`*9.>D8Yn5+bb-<,%KF%%HJ=;.\%r#S2!DI&%uV<H"*m\Tle3\ejZ;^]%6i]_#seD[oE[Is%`%%%E=jB/E?]+,%4F%%kIhEp">W@1'Zag!<&U,D-WKPGu)3U,tQET:hAs;%#B9Z/:fq-O@Wa`.q(c-K+0^UBNmi^T6es>/2Q'c*.EX?s'cQWka_!gG>/`jdktCTo:ADoLF:8*^lNhm5>!2ht0GGmO%Qg%%m*t*?hUr.q%.t%%X#0(@T;J]$4X<YM2-7c=%,\:V;UVIp%6G%39.b+m-f)4H%Xj%T[I@0Tt[22!FncV5%&7mg2hg&BMOKj(.a#VR^a-n@5auZCBb7ntP5Pn&%!F%%Q@.PoiKQ^.24aI'%Ct]%WBiB>jZ;^]%ah)X:eW[qoRFHF%.F%%9#\[#Lbb06%m%%%EJD\<i0mqp"XoX'%Ru%T>KLX2rnY%bMOKj(,pXi=C`8=k"'F2M3K9'd^r4BU%<%%%>!CWg$=u#g%!F%%EZMFZAMKboj9t^3%n15eft+F:2NSIg%D#<;F*Yq*F:8*^l4mhG-C_?B3/l,l%SI%T,U.XF"TCk(FncV5n/mOD90duqF:8*^^+$66.L8V7<2%`*%j%%`N/9OWeSNra.[5%W%*u%T`$u)?^.a2>F:8*^^l-(">eZ9PUNlP"%2P%%Lqad`NSD&n%PG%3fZB)sNh9Ln%4G%%7]"88j9t^3%ue5*>rROM2Hj68%`pFH(*&r_>N9,:e,OM_.Td/gc3J_0P<?Tgq!)o-+58Rn4GONH=,>^,CmW3>d*j\Jf%O_M%aP%%9^QLTh2S]q%6I%T"@-o^;_n\jF:8*^l]<m?>@#-InqkJO%.[%T7_k@$]`i%XF:8*^^E!(7>VX@A#.jVh%./%Trf?W7O'"O$FncV5%E.+OLOJKRF:8*^^k64-iSVAV(=a-M%*u%T4`YRYc>hO.,uMO.7ABba$#EbMu2"[L%.F%%f>qF:r=6s[%!F%%bF.b%p3fpSj9t^3%m=%AtSh_=jZ;^]%0V]Ls`RTpofMut%KF%%QH@8dDq-uMj9t^3%ss%'>ArW,jZ;^]%V%]LrF!ZYoa/[G%KF%%lVsK>[5>P5j9t^3%5mFr20W&gj9t^3%ct%'f\bUqjZ;^]%9X]SAQQ6Uoq_@]%E`%%Pr_MeO;ED'[OiRBA?RA?%H/%T>"Ho!\\rs`F:8*^^gM4P@=t.a,ouP\%oG%3rIpeD-f)4H%0[%T3,:Or)Uc@sF:8*^ljEhc;?kKO@C^fF%cP%%f<-d.hmh-[%./%T9`d*?G=PsMF:8*^l;h9->uRjTF-!m$%1G%3fl3s+NtR&n%Du%T>#YkICf^GPF:8*^^dNcs>Y@#C%NI6W%2P%%GS4il%G%%%)2uX(urAE>%h)%3FY.j(q";kPeUF%j47A&+*<]V'(e)/O<0!p5_.A-o\lFDnjZ;^]%JO]L5[1>YonIC'%KF%%5grT=F]Zo=j9t^3%Mb%'+@s;Wj9t^3%M)%'2_PDjjZ;^]%mL]L.TPVCo#pPG%3%%%URuM_Qj,Y/%45%3"#;.T%KF%%/0f^jCg;*hjZ;^]%k]]Li/Fb#on/X5%KF%%E5O\.8_E!nj9t^3%R]FrtCOcZ2ooI<%t"",pAiAdj?sPi%uu%TUZ?#S]3fdPFncV5%gp2NL!mNAih-Fe9^,b)c,WZjJZugdE2(R9[Ub(5q2Z]^"0#H1]C9+$3AXJP[Det%FSiWl:[M@Zm#?/]c`-'!%=@%3`!gKgqJc>]<5*an%!F%%82b?+HL+7:2NSIg%8NAt\JYUgF:8*^^ks=*mKR!o,4`fr%PP%%9BEPF-f)4H%5/%T>7\6%"TW,C,uMO.(UK;RD0m#r8a9O5%KF%%>@Jhk6SA:JjZ;^]%$2]L1d`p_o&e[V%I`%%j9t^3%(?5*_)FTPj9t^3%C6%'Z;JT^jZ;^]%?R]foh5D8o:1mm%KF%%_qCee&^uY62;6If%SKnromCTiije^U,A"#W%iWa6.GC$AO%N7Ej9t^3%*[5eSo!i,j9t^3%RJ%'$OLf8jZ;^]%lH)X)(6bhooOkr%!F%%X76#.P1^",24aI'%BBHL$,o)CjZ;^]%OQ)$(cC;lo@UZU%KF%%gDR%qg=WAtjZ;^]%7k]LT)ubKod'O5%KF%%_p!)M_BbekjZ;^]%a8)rbgaGHo-l08%!F%%cX+]Y1/mq\jZ;^]%"R)7[>(R>o>K4@%.F%%E>GT=rq6s[%.F%%L4)8Jf7)\!%r`%%`+n(-ODeYZFYQ%AisV.ABi:t_G+eUO2P_/_%!LF3NdeiJa(-^qRP)MRf<hfZjZ;^]%$g]fDmRqGo-T@d%.F%%+KG!,LO0U5%@%%%dGe$p77lWc#UU#uF:8*^l5H9>>l3DV17-,Q%\G%3ED=MhNZge>%q[%T':LLV7oFU8F:8*^^V#cP-$3u]g\X_0%Du%T>I*@;+A*:CF:8*^^X\eF,>OJmJ46ul%D:%nC0TOhg'7HAFjEtt&c[uYM".#gXP'%;%J/%TM=9TR-D;G(`g$]"hN+'gjZ;^]%Y[)_Vj_-Wou:Xi%LF%%!\$3Z%6u%Tl`3GH7+$URF:8*^^n`cX+AG'?^V)^5%sc%T3'DJS)-AV;`M9GaEG(S9mCOD@%(q%FM",.^]g5W*mA04V%uu%T%Sr(#[]uA+FncV5!#Tsgm205*F:8*^l!.SY>d6Uc"Z9hf%ua%`0ONr%N99s[g\X_0%5/%T>l!RME+\+\FncV5!IHR097+u1F:8*^lT?L8l.2uS=OY.o%bd%TG\1[0%!F%%eSaLT;LN-*jZ;^]%KP]+P6+(RorG_%%KF%%+73$NbNAUj2G)c(%bYONjZ;^]%aa)E1T5.XotpC0%0F%%dgjrqFUIIaiclA<lUBeL>&4gt^BZbgZHak_j$-t8/#+DaF:8*^^p7I3>A>P)aa4R&%t>%F],+A%1DUrldu/jWjZ;^]%GH]Lir[bIonIC'%KF%%E&`b6gdAQu2q&/4%Lt%2qg=EJ9S'UD=3U[El$r51m8tQ$%!F%%7XYfB\7ooXj9t^3%G'%'+GB,DjZ;^]%0N)X(5)bLoaqZ*%KF%%_oCcO7^/@[j9t^3%%35eZMQTpjZ;^]%bB)k+!+[go<&=u%_`%%JB`M-I5tli35`:M\=tGtlRVOG#*'8r^Qc'nV'4:GMi6+>UkG(e,"\<L55(1P"#u<(gBmIo%</%Te0]1JtsKHJF:8*^lpF+%<O]>cBji4:%@P%%9.^HbN9=V/%su%T>jTamH&#%]F:8*^^N/=.V\Yl_Z]-m3%Y:%T_q+0M137NtF:8*^l`!9B>6!/p"rZ3=%gj%TP\8ODHKcs$FncV5WL@s723/WqF:8*^ll,XJe(*"*qnWkI%./%TeY5@[S@k@(F:8*^^"oW!gP*TrKQmBg%7g%%m.t*&oGfH;%u/%T>L[7fE53PFFncV5%0-+$ZoIr:p/#@mitqM8PW?V$.?^QBSlBPK,J'0fgP`-OL6Ri;sMUMKMP?WrNSZtl2</aU%.LbZC?n`N-op<&g=ID+E%lI2^[h[UWN?tKn`sqJ.mhqIUD=k:*E2@@H+.4-(!K/U^!Z`b$',7,,l$_#iY`-&@]--:^L5cH;ItMjrQZS')5NK[0h9R_bJdS"/,B$!KCr!b'dtJ;hsIY,l!i"DAU7])M_tijj!^nu%tVc)2@"%@>dXX`^T!;U+nM<OfHqdE!$@:7QtD)sn#j9:&*HlC3Dggp$EJfi_\$M)87-;T6$"BU'PLAJ@X^!-#]Q%:atEgf@D8*7!BI5oj+?RuH)D.;>L1jE:A26qm8o+uP:%/ZG$8^=[,SjOk_D3pqaT\X9]!9M<7`\Qj37&()lDcC2Sg9O,YTgYj9t^3%ne5*94Ybh2B`I6%u2,el],h&/>f%B=Y*up%.F%%tM2(qtkeq:%QF%%ZZ`O-Lsdl+!etRm%SD%g.,l2A7XihR6Hg[E%2`%%@-]f_c>bLa![WRAFncV5n?BOot>jnDFncV5!@<lbtI3EWF:8*^^1I(L>-"ZLE8NmA%:[%T>f?!kpUd+UF:8*^^:7q`*hI.n$RE'K%jd%,96S`<F:8*^^e?!Kjb;Y<6F_r6%#P%%9b.6$4@'O(%2j%T.EI`a)Ske]F:8*^lJ=9l>6(K]IY#/]%KT%%UeBJa%c`%%(RX\SFncV5nEoia$iRj<`M9Gau_ti+ef8on%Yo%T1RasK4QkXuF:8*^^s_\g4p^?m9iDV=%*u%Te$^/hSj?@(F:8*^^^gP`553^Qm5lZp%A`%Fg6'W'2-7c=%YW`f5<rtJ%h/%TqMZJ6\modXF:8*^lJ&ZIdeZ%"J@]t<%YP%%$Yf6"hmh-[%:[%T>q)e_HR`dhF:8*^l9t@BSgf`8j?sPi%,I%T3DDZ)C:PG#F:8*^lmAG-08#0.S79.*%j!%3ciTFU;J#P7G0tj818^TeF:8*^lZ+Xjb:j46n=@s#%H/%T>\#2G+6#:]F:8*^^"aIM>(s#\F-!m$%Ug%%SXiqDhmh-[%M[%T>(oes)KEenF:8*^l.>9C>0G/s8@CfD%7$%MjZ;^]%(&)Q;R_1ZoZDZ$%EF%%FncV5!>,RFE0PX?F:8*^^?&Gj\U,RP2:F;C%LA%Tq`(&_,U4_%F:8*^l/N_[2DQu=@dlfF%!A%Tigf'7V,C:GFncV5!-R1<RgfENFncV5!VMKjfQ%4bF:8*^^09(b>i8L.P?:$#%WP%%_\e[uNtR&n%i/%T=0S)6NpN#RF:8*^l3uSD>e@8sQ;i:q%]/%T>MHD(]&*dLF:8*^^OWPhZVGl8#O?e<%V/%T>;YYfH"%dGFncV5%702=fVXd)F:8*^^Vs(6>$'91tp.O6%:I%TP6NZ+l+61IFncV5nK"Vtm_q91F:8*^^P:B9>&3op/22no%r]%TQ)Lkl>^n!W9AQp%p3I+?J&TUE^#JC#ZQ`j=G2;R`b\Ptq[CSU65MjQ@`m.5s./TP@9T4-'tRJ"QTJMmYrH=&&5mY"oCZA5Y]YBrei?b#Y;?0&\k8P_9fopsUq_=nIU+q[1N=d64mdhq`VKBV+l0pW7VP4$u`it;S9a-UU%!F%%qFs$<H(-$62apch%Jj%)FncV5!tAR[mo<@"F:8*^^BkU>RGSc_55O5`%(P%%LR(h!4@'O(%8u%T>B1Si0W;A"F:8*^l%.mL>\"Xa)9Wlo%Du%T>efr%J<^24F:8*^^ae(!>4)hXW:,%X%Y/%TDiGoS-tMG(FncV5%L:f3LV^"nFT#@tp[DZlSet\.2ooI<%&@<Pp;[X"dZ,&)%DI%TVBoT,VBG:)F:8*^lBuSD>OL#6McBXC%i/%To`K:$&^p3pFncV5ntn5nX+@e.%`:dd*S*![%`A%T+%h&$*W"Q#+5s*9uSfUg%`%%%m?u^Etu?'s%`%%%+1CFb_W<L&%.F%%LpTNZmT@GM%.F%%9]fqLEl^E8%KF%%E6^7#(m,\@jZ;^]%7k]L[`WM;o_?u$%`%%%>ce.P2:$89%KF%%r6(=#17A\:2;6If%eYp"9h#o4O,fYJF:8*^^Ymq=OLqtWn=@s#%,[%T>jE1A)q6e3,[b9m_ej(JHRf/:R'hbgF:8*^l/HSY>_T1o4aQ^Q%(j%T]<X$tfNB\KF:8*^l7<Sr>B0-D;UVIp%*G%39PTE^-L>s2%7j%TU&>LMEH2+!,A"#WW!06.b*>@jC"QT/jZ;^]%`%]L-)o#no&(E\%!F%%klZU:MBOW`jZ;^]%_9]L\-aZD4.kYK%KF%%$BVj5]O5Ob2hEcR%M^be4C!0Z%#F%%hKd-<$(2R'%KF%%E.OAd254lMj9t^3%jVFrE:?X%jZ;^]%R3)_%UZsBoPb;?%.F%%+!B?u+%Q:F%!F%%=CO3-_dtOnjZ;^]%ZS)XrZH@go^9b"%`%%%rEZ&/SIJ*)%m%%%pQb?J[0/]]TkKSQ3IRQ+=IMDhq9NG!_MOM(7\@,eLIMN=1UJc3Djn5NpFW`!jZ;^]%GQ]2hU#Cmo<q)I%KF%%!Q[4Kf&0"P2ooI<%7B,*FSfR2X6<J%%H/%T>SZNpLk&,OT)Ik]P(?&1[,X[W@f0_`N1tl7;L@2,:6It4t?uUR%!F%%3J\&[8pL!nj9t^3%jQ%'_.Zu"jZ;^]%i^]fdf%jpo^rbM%!F%%>V*02Ut>C=jZ;^]%RW]f7m3aso;m+*%.F%%+(SYPERjE]%>F%%CuFeeG>1;O%PG%32]0"Y44cuB%0t%nlD(pSjZ;^]%Mt)X<8E8ZouYXt%KF%%72:&)]CJ\9jZ;^]%SF]t7H#"_onIC'%!F%%7KKG`.8R/Z2-7c=%F)Fa_MFuD%s]%T$7;X;FTR&!tj=tR%!F%%<FRN1l0o;D24aI'%2$A'qWU\[jZ;^]%>+]L#`&j`o4:,3%KF%%EY^5OK\3NmjZ;^]%$2]L&X/8dol#+#%,F%%Vu`*tud<+aiWO]099D`YOO:e!%oG%3fWJ)s-9WZb%Cq%3&P0.Y%@%%%3P-gLj5k+^#Z`[N)W(ESFncV5nfji;+0^QSF:8*^lXW2V5?&s#H3=,^%=P%%f;VNX4&<tg%RI%T%dcTudUZ9qgHaqjP^bT"e$(l>*,@HUXt=@MF:8*^^OkeS;AC*h%@[&S%lu%T>eKSiHck%J,uMO.n.ii7X=5ZP+sOc[%!F%%>ambSa4]Rt2(nIK%oV5d3`i[EuD[Q!i$N(lF:8*^l'jm_>E#SjWT3dB%/P%%mVj9!N-@6X%DF%3q5s$+%p%%%42ZVq2B`I6%/5]d9Ce6I)l17&;_pk1%.F%%S::6!Ee;/#%KF%%M!Kfa,eXN42NSIg%H'MeeXh:&MOKj(`DhA=U`dgjKBE<!8`%\bKT.cL%KF%%$``[NEU]F[jZ;^]%(a]Ep]P+Co(jQp%<%%%S%TH/>*C*=%KF%%>Dmq))*dbdj9t^3%g`%bS]%H^2NSIg%M*3XqB[>RF:8*^lRr9C>]jsnZ>"nI%DU%`ILlCe9$9_R5<rtJ%>u%T_p8km]4p4FF:8*^^'>oX&WCk0&0A:U%6I%T\4";T)!7@I35`:MB&fafX-<^i7<m1I1a@3lD%;I6FncV5%c2+st>jnDF:8*^l(*mg>ZPmtdZ,&)%"/%T>h)DR]E]s'35`:MoDQ-a$UI=_St*f3#bp%)a-_"EF:8*^^U#B2>$dfr-t^Zb%(C%gt=[['F:8*^lD4S5>n5_gek<IT%1u%T>;<o6L.+,VF:8*^^R+hLlJ\Ae\=maA%i>%,sO>MSF:8*^^6N/nH34&,CfCJ3%5/%T>=#q\0JC+4F:8*^^.2!HrfcOL"XoX'%A[%To,e>,!>OU!F:8*^lH2Lg);>YN]_YQ:%nu%Tc>T]9AodI)Mi6+>oS!0+CoZ2snp3`NT)JNXe)Y:E%4G%3f"Id--L>s2%F[%TeP28Na5GkEF:8*^^BY(6>R6mTER9HW%Yu%T>s8ZC:)9^A`g$]"7(a"Aj9t^3%3AFX9?OHHjZ;^]%[I)X!PLaeooiVd%!F%%_$o,H+%oH(jZ;^]%r?)rT"G2[o_*_$%!F%%cd.,M/BI0DjZ;^]%-M]Lp[Z$Fo/*;Z%!F%%d_:d3^*Jm)jZ;^]%E1]9FdnZ"oLC0%%<%%%_(VjXm"']V%E%%%d]8$^`1"YHF:8*^lIVma>l/t:0ogne%:i%nr(/,B%(P%%E$k(S4aQ^Q%uu%TUaBH]Q?(r;FncV5%h,+4t>jnDF:8*^lq#_8Br;\m[8h.,%'/%T>hT+RHg<%"F:8*^l549q>Gb6+^pi9K%s[%T/bQECd%,^CFncV5%)C+8XTj9*F:8*^lOq99>*G^VM=>h-%SV%Te&NI024aI'%4m:3k3[N3jZ;^]%tL]2996Dfo>B53%!F%%WoYM+XX/NNj9t^3%.c5eZ$\7F2hEcR%duH/E6[D3%!F%%$'>[@idQ_`jZ;^]%<,]L2h'paoPup4%r%%%qLNc=N!`^kKp!`AT<M#W`3N1KM#Z:6+5$^E%H%%%bg"1^*guB@2NSIg%I-<K;9TbPF:8*^l7SS`>\RGo4Z.tg%cP%%fNqoS-2BZb%[*%M0BJRLm&\j@)[_/;4g=Q=hkVNGb8!o2\dkuc-='DWR-PP-@2b,KqjJVAm^6l=V>S+K2hTFIooNS,@r1GPS6b(Q<5Y)!]Sh<E;->a;7,GGhJ>>4$04h0lMEq-\@8mqOIO&P6k>=W<Z5)[7.6eVn!tTK++EA^/Sf7NM%g#bn<-LkS$7?\'EU:K/XXPO[2=g$&EmV%n9/:GE>5(Cd%1GAbti$Ph2[cc@$SdZ;&o5JAr=!@GuA5:%9eF@&&L;o\B4a#2X?'f4&%UUc2K/XLA$0QU^f51r&<GoT$W*mS2/n3'S!(<f&M72b&N_4Mol:Bd9>l.[tZEWW%>hA?k2g;lB<?@dfZ`5l2<0OL\*]KC9Q@qG[7cB/9_6u+Srt'VEnm__L(cJCLe1f+Z4(HL%31blWF"#<t21g^2&mTHLU']'mj<.F&`%USIrJ(r[C+nZ_pNO_/Fe!SEJ9TT>HG^j&D#UV6LIl8%`NHk$\UmX&(UUT>?K\8LFSt_%\NbDfD])0dDAbjro:2B&Vio9eQgbhm1/nbL-[:c&=9`m$hb9_%%+b@>XrOm9eGH1LCjl$HMd*R_);S'Z6%:W298T-/3N\Nka?;DtcGE1$:;W(2Y#`UmfS8of*]F5ST+E7m3_c(X>a_u>HKdj&R42'tqYGM2m7r;SGIS;SWc^\@fg#9SFL<6&.`,[k*6gLknXg_rct_\_#C5o2dj_O+,Ng(]o7c-E(7m=t"-#NE"AA+X5h,0ZQ%:W&UDk"3%7GB2@nlP9gr\PD;@QYm:b<u90SVU9]ta\%fub$ZU2_.*AJkn[K+:JOr=8^LV"RH2^?ljSo]k1mRLQ3%P@'1m:h50-Bk9ifi3%>HWqZ2*0@S?tl\WM>]CY"&VDFcAnj!62u/tL_+A[,\*J@N:8iH\t,AP+TPNOce/JNEhE'b/HZX<)f=U(HZ"/J3&1FU;tM:Pm&"YNYLA3G'N*(fG_8j_\t@/P-f"3N(h#HU)&m-J1t&U*=ZGHpG&D"UNE4!31LAS\TE>2>iZBf:lf>!F^l"gi`_'CRbm=*%ISXk3&EnQ\\pd#*/EQ#(RSkAt2&MY06m/$e^&YZ0]f9/"p+Y5&Y&JNo=fVg,l&`Nkd%BGb\iG;m->`O9X&9_s]r',^U%(\bDS<H6Q_ABFK+f<5/&_a)Q%A['UmZ#ecEuLsPEW3Ms3<s-%%t`[QSaWi&pU+B"+`;$>fQ9*S%P9'4Of/L\f*UQprFR^p&V"Nd%ADbej"u0W"od%rD7$(R$QqmkA(S0p'3F%gHXADY$A8mS&]Z2'E?4pk2U^Jk;Yl`9tNm*@LeusljJ&`YHr7@#_fr[+LcXJA&[JN\X-ae1LL5%A<'Gd]1f,c.Z(An2mC"e#Eu,Cq2?QrQ%ATHOfBa-Q&UGk>mO^)M$o^5B&!Fb=&&^J_/_`>T+uoe5S8Pd\%ZDACE%&I4Bo'#Jt?i\;E1F,EE?-__+!'4#&eC0""Cum1&D'2b&D<U_SqM^q>OSC9Ec\Er%q]b1]'"];KN.CU>>I[YX^6(+'BS4h$9-mXLZ-54)HY=VSTau:qc^G%[O->";W(R-%l+A7<r^N#>tk%,9nU-.L#]RH$?$NXLo_[D&ro4%2/(l*Z"3Zp;(*JGpbUrbWtO5pLjMp-%.i'=t3)AY+0iN+$,!c'L7367t@QfCfF9`g(4W#o^GK/#E&E_"];MVVtimKu>blYa&eb4(_@pPN_=bff&ZR)fEkGAk_9X23$qtq@f;?(q&*jh1(o56^2Si#Jt3bE]fH+-<2F@@$'nW82X5jB_m6+A[7ck8tpXVB:beh-?ldrZ(fk$4<*+8,etBC%12SfTB&6jJ92Vuaj`1=+ef]^NXdhEA%f*VE<+aD\s-cSVJf4JgF9pDr.STT#J>Gl([&07)&LN`NAkkG,e'T(sY9sn:($HsIsZ<b`CtnrRd%OrbX.-&5oX;n]#$+IYsXr%4O`G._OAP'k=P^Co+H\7*3+tM[`EiJ3]Wt_@JdgWq>>L$2(+J`5Y&c)N*DuQ7Y9Au(u_b%=6PLih]S!"5bX`GjQ!1Y]7+DG,pV"Zoq,sg7^EI^%HS#\cC)1JbNg2fo[eZ*8QN,bA'EXaa`&X=N9X;-c6&N;d^Z]<rdI<V"=&80ohBG"ik#QG+.](XlH%.jH-65RC(2MAkb:@7fZ4RuGOX[S-L&'i49KWMK8qY1KiX\0)[LOBFKEql7#</3?td;"8P&bddV+:uXrL=e3Tt$<$em4de6!Fa-&+P`Xrm)/^D9$;H1XM_mP:@kPMeV!o\WSep`3!D<+>Rc*&ZdD%d_l+_HGIY*8f%";->?F^*&^Zohm_i&tXE1G>&[1`^rO1(e>WXq=cDN')$pK>l&UW)W_'tI20aK\tt][nY2OD-+&_?oT/nJ@T&sb0huTB_OLmPsR&=^osE&>uMSL4tL@TBY^rY,-4&EPC8!KWl7%07[m'O@dZK9>1GXlfnjtPY,#t76fC_!>Nd_a@P;25oaF*qV#)&6Xkt=Y?90RU:#H>[4^D@:1#S&s"0T#hR';LaI4-t$GjFh)B0?&#U%DmI1&9g%`?mLrA4S%R:[9q`@p4:#:#0$4h)J%8AbtI3=(J=Bn#64W`[i9=UjBLQ*l96"pGFE:*Ic&4ko*tH8`p%7)H',On3-Xj\sk>]^iInNMDTt]__:ZH):RS^f12@pqYWm[Xdo&2f2b>;68p&6mosZO1:W+%R6%&YGb=LaC8jls1Z4>sPWQnqj^<ddGd'Z@#>/*8Wg2QU.)nS]Y`?%Sn[er5$NV&-W4GL44Y'&?ZU9f?\F^rT;Gata$fX&#\oVX3s*4tU*',%e9+s%?XrT%(*'ongL-;-l>U[peq'nLO?Bb3Y-A9GB/>T5t:BAPUJ=qO;U3`(op)$+$)/@7e-%/4m&oGG#:96m6(sFT"iSq.'=#HJqoR+9:b/ab40GMf,"FqHq,/j.d02dP4>mMu$!#03BYRb(Wjl1:bqLp/lkp&Q`Mjf'm_Yr)R1BCqko0;r3Wl]lkk.HbG?N<6aV'G\'aKp(^[-LhCnnbgp#Xc`*1a^mhaIEnW6ojWq<I`>DiIN;jaPZh$;:pTt@'>e:[PH/cTlblhEsM;02r*_jBBfN-q.uF1Zt"L'-\*Oe%!EENBq6'Yd;)afpOR)`4Brf&#dW@Ab^AsCc:p$Ng4G_9k%E*UoQ:l;_'4=X.g.;'OoIRCBPE'da"%p4+(m>GbiDKU2s6)(W@opEaBhE9tIt-5RS[GYHW2(t2-pd*Y8/h`8=qW.L<K\$fG%77,!HU#Zg6s-UF)C"t\rtbc[Oj*@n2)ddfo1f8uIkBtPM=-N,o]&Tf-[k>%aOe!`Qo>ujAo4`f:-apaThh_(+(H#Fk[0)\.4_o5IP(QL=5MaVP4<^\%$lE61MaEd*O^k(pn,]W_qA0/I*b[jn'tD#7te0.jF9E<,u;Aa>r+dT>DVMjR:b@-i:U-P9dGI11p]sYcfCJZq+b8iuX9JeLjS(9Z;c*VkPqcrh_#Ic4nKqcdV(>C.=rO<]W\dZYH&`YUbF?/sr,EGF:%gGS%Q<-`U*fl3BnrcL&G7GDg=m9s+BCqVU:tC/Sa\6.>XB")f`2J:Lm2kVQcK6!'&up_(F::'@1(QWfpKV)[(3`Kb#=cH,-)KmFkrOYDYC5V%p\s5Olb]qm0L26+\lU1kaNE'(\\AKhO9tl@7&Po]A/hp[`+FI-Z4I/9Rj]&"o\Y/f%Kg]QL7=Z=]/I;GtNl&'B0T6$b7[(mhIh[1920`fp4jZ.Q?Z-8<@@G;cZQ]CQQc]ou"j@\XL3hDnaht)]Mfmj%`V"87]Pr46^Q(N$*ZI9=[MSI#=[UQ>-2L<$0K@.^]V7o:lD:)N(36A;Grp<lVQM:G7Es8W%Bp4g#fnSAMR>oU\beq"Pf[`.iHOK70)<Gli^JpFI6;fZ#a>"K*'f:]`V\8!TFPVn(q.ps(<jFhbd?nXlMR(j&/bh3Q?EU!<^$<p,NF1*o_5VI8?#(f%k[-,<Ihdq50kuM[k?fiIoa'n#-p=4/i_iqhiJeN+i6o]D2n9,=q<q!<29TjDnl(<XQNOIs.6$:bO"',9VhFVJ>tHksQ\tZ]i:uti@P7G#rOkOq1+#6<U.N(1]3.?@chW,-h#QjlBo:YN9#Z@7^Y88R`Q6Gc-p=E:KGQUp(^<2kgd)_13jlS"+EaVSV]7e1kdCn2?0GFAX1*YaDG4ccoi5KXu3^RabX5@%E:-&fkV7!mi5(_1\ja</JDWW=`B0?dnAFj@G6MVW?i2J+VH5@(;tjMoVsF%%!G7YnN9h[F:ChRWmbXW2O'9SfSB4heu,ru_h.i^3Hpih9r+fusET$)kBTWaPe`R9`;>L"L9^.Ms#g"T^g6boZkg7W6fVII1c:G@\j'h9(oGdHceSe'/q0+KgIRu4Jc"-p)?Ql\/-hMl504;IFHA#:#0m95OEtPe4Iid@+-A='f]tO[,P]B+:)kLC@`tKD!SpT+'+/);F9.B/;NMSA\p)_SrXXuAH?X]$[c[dmET8FKfk9(!1X/$\QIsc#akBBGF<+Xf"mc)W@=NX`6Tg/#3b0KEXm)!>qXE0_E$89-9l#GQf4G#f1Y:.&U]+oT.rC!B6up+2i@q[:Rq1K^>JNT/RRp07dJ`)Tr]ob5c<5AH*D2+WJU`_&B*hj1AB5!R8LffCEm-bat?7jg<eX:2P\38E-K9jX>HBF\'.(3tdfM1:LPGI_%cs=aHI]n/9X\Dj4#`&.\HME<EpUL0[88DDEseqlY`IiD$U5"2ria.Um]h2)m,/P7I%Mt49F#8.s9AQNss$)N#r8c:u!,QHM)S>YYg[or*Wi=#J%70RcrUiTUT6X"74SkrcJPqZU.R0[a%K.\jC6RfdKac#4q=#A57fA0@VBKtm6ZTn`nSgPHkkJ)hO((`t\"_)>5FFr/MI&ApfT^plRm*g2&6a_R48"b1f$WXJTX0ce&J+mfUDUQ4UBZl3M)u-?G(=VGRqZ7Wu8&R0q,qRu\K0\L!(kGpn7)t[JcU,I>8SAUgOXqhZ,EFEntH!Ui\a/`m^Xe<4,9@@&=6T#eu&2(M%,+i3Q,jGl'p4S#Y^JQZ-AVT%/<ROJ7,eDX^Q,_Dp<$dLu\W.?J142(9RjMdK]7lJ*)WNqAC7b(rEV.38<qWcA$A@agGMopNXbroP!KCftk;_Yb!P9#Q>Oc&]+X-^mgB+[bq'NiM\BS('OLaH1SNhdo[g:hs@A]N8bk"b!1\!/YQjYdt14t>VFZB^NS?dLAn?+@9hAV&C/Wi$NO,fm7tE7J%/S"8C)J5<Ib5$!eB3'.N]9m"ePa8g+>D!5[(703j4(qPnJ@@@tmtSf96SD)h<bfmf)HPn.oM;,ta>NouAU/\R`[W%?/%3&YjTI765H>i`H$gZj:A'&sc`*b(:C1cC28Sb[EMf=mrm4nrR&Qa>-@Q2Nt:eL3u^?Bcd:UF)CR>=Y8m+#C78BS&<ouB]_,lYb^ZiG[@B9`_6E\NQ22gZt=I0"9S@mecuGO[99[q!FaV=!tOk19R(H7Hr*oH,<<ub4FM$P+*]'(<]Bmn<1=9;,3D%7PA*\'^dEVnIMoB\WMjDQ/l!_a0u]OB6kIt@Na8+1@@(()*BWo*`9,X6R$<r2A]&gl!$HIQOcA;b=;WTVk(mX-e-O^:!s84YS-I27?7bN6k,c9(K(ILd09mh8Dn,8t2Ml!G]^n0*:)HU4$EA`aC@\N9p>9OQrF76E'tr_aWFZF1I4)H"R8+Q#^I(4X0pqA\uk'&"*:<*Tgfb..e7)-s;O$%jcFEWo+p(u;Y<`lj@*X$fI")uiec#dX#S&"\9@eeK?:l"8EFnIgithRe5$;+RK]o"6:%4b@$9JuZnVlhUb.U5/-s_mVlFC;>U&GP-BpM]p6]2_WdhA>2:K(]8L'5Bg&dp_h4][RoL8JOWF"!lE]Yk$e/E>Q$hhZENV*p%5GiG9o&t^$(Dif!"4G5r^j2!Z49W`XD$P)e-IZJ$ql9]XKZ:X>2NH_7tn&!f2r<6na<V7DiY2cs]FjW.O7sOV9VF9F\#OpbJ2I8#M,WoH4MmaeB@6c"5FX*XKFB23Bc`%04s\RDX&2=2[FEI3)?lag+!TE.Fg$'cg<Ohg7(>%SrKZ@0#/U1_7g?DW,U6;(K8$US")0JE5_8N&jh1N<Rc('/T!io?qet'\U$FK/ZVFnN)ZDU'TL2(I%ZAJOFe@"9/9&3@#fh8-3(@Zr4R;,GT)Ul.PL%^/og"7QM5;Xl'.+`&EkNsY%n_=kUCCh!JpannZo3Jqd&9iaXE!k2l<otpKMpcBBsb9Y;DqahAB#j#RPh/,q;E$N>l#/Bo8c`)H&L@%M`@=5,8J_Lp/Cc%)koV[2(e-DsaoIg0n(r&rJDTWXOAuEmFi1tf<j>+Z,7#BKfN.6-sof9J=E"Io!Rdme/qJ/:/eDb\7DuBd+S!#kLR&)b>)e1PQ9!M3\hHjKr^)C]>6WhYK%t81*u.;N8W,!7I&AdbPi\UN8MqmZ5UU%9>QqtW=4B8Qn1X'46WFfo55+(55$XoDX8k4Jn&0;r?I]h6G0E<MRCt"rconJ+6JVri_8fM]\F<Mf>A-AUT7fd+k@FUiCcau]'n.fuMXOZt8o,=VQ#s.'"MK1QU=:LYS#$fK$cF8WI6+ZiMNPce@cL,)OLk!6l"[-KqD+fag,-VS#)T;-SPuM`^fcX>]`E8nH#;Z)*_Vtph&P%@J)>$_YmpI`L]<@V#/r5E<+:OkcQiB`*ja,-'e&QL^h%S7Nj/VX0=',2cKcg'J+hO^MkouI7C=GicJ-4Q7$F:qBpflD0?SHslI*3mn!f$B3hGf1h!@YO3'Z-+tZF'E+(G+%Km^h3m6ZiaJPV=)"r+a/<@+/G^+D/P=p[ag,7gdp(#*ETgIl?3)/hu)1baNhTbX8n<SAV`\qcu!Y=TW!Gqf'h>('1)\p]"p7_&D:ua8\SJdl9^,FOKLZ8t]*N`:`=A)^VF+f2[$thaV'k)ffWO3WDhiL0i&T`W0L2bP`3F,arAZCeYG\U9%SmP!H$D-Ug"(,@q?"KaC:D"GDi<QE'b3TP;YD&b@ju9NL(Gi5&[cjb5nb&X%>f1@*q.8L5iARS]H$pWCW(:BgXc2)imM;I#sa0A/hOdDG,.RpH\qp78C)9n)2af(#Gd$t1g5M_>NIE2>c*&*G^k(3=83te,T,TmMgj$HSSBZ(DSm.0GI$6InRKAH-.V/p2WkKml,a0RBKsj,o-@+(B(a#8!`bjnu`mTqno^@kN;2JH2$Z;Mfl:TG>Bk9;E)6\:XSs@50-rr=TRGgN;bI-8M=<98=:ML\?D#6@M")TZXlbKn9cJ[j.;/PiD6b!S8K64(jU]cUu`Y6\E%*A7eb^umo76kTQs"L]109YF(!oj&\N=).Ko`$o$C@jG,LbIN<7b`Q")CErmnLY(tjDpMkU])jm8ZY$X[[(C_YR7c'ApEJF'^iR>sY2+O37)&(=,2ck'5"n&%/B.W9ZYqt%pg,#iJkEX_I=`jYO70Fe*M8uT+40-$df7fdX\]VCVS@LqdW%?\':gHbGC(55KBX,$A0qtn;c#P=0mTjg='+[fs%7\hVqa"sS!Mp+_0(g#%h]!AS$)c_t<QBUG;.9.c+&jnm]Uf;S:h2#SalJ5=bD#k:1j7>i]e>D<!pNaupt9B);2.]Y\+jLU5H8_'C\ahWc`=C?g(3R71+4%c6uA)J-sQup%`WsOOAI-Iu`Y1]`2g1,Q>Wn`>'q.6Hl(A'!X.L%Ru"($tNPL"?6EDgNSUROF''EnOLL3qpQYqFS>"T&p04;Ha5drM1qQk"@0=m0-.c>h1%Wn-=\Ln#6F)&7B2T%rOHja!6N0b9XP<=.!O&b#]!O,tn&F'C/eK"<,n7-p@r.n]=GDC@gpY!UpL:Sb"h7GQTaRI=ado-,n]Ykh0Eulf8GRZ-;qPe*<h]2q^jE5;""sN6)^nJ`f^:Zm0ZpmGPjQ0`LeGI^+d=)c](MI(gk:\kC0;='.+1eUe,S1`]'0T"%de^,t=4.jeFGVF*mZb2?X-bhGJ4b`*&>:RMboUBqLso]G+`A7J7,G3Ojc&tP!<+VcZhl#:6ONXsl<?5_g7h.F&?W$VNJ>XB55UR!91jjdg^o6`2gVdXORsUIhB+n4)8P%&<K9@1O_B/U^r-qBWd<aDGr*t+g9!@;f\0H$:.GdP1)0EE7F)_q>2*@8cCsg6tcCD4.`k!D=;/oD88O"Tir/6*F26!>;;=.=;kbWBJ`\E+=)04-6[Ub0dHMC8q3Q]M:,*E,k(Y5e8_5^9I',SlrG#2M!caKF8MJ&sl//^Em"5:ej;dGWQl'$?6j6iX%U]_;+Na(nu-D<\Q/[1pP'@2TR'9aqdsYDknA)mZ1W0T&(KMsoq.7`M'a;,V\Q$t;CaKaSI)<;'F)ZSS-jSOf*g>GT-;74RX2&!=G:/En*CQ3ad!#\r7':.C0>7=IC6AG>`GGP*qXt7%.=fs1C%mO^"V])^27l_3iNe<c%p#_0NVB=:tq'E8I41gM.WFT+SU"HL_]G!L$Q,k*<+%PQ_MJF&:.%#=f50i$R+E>dlb*%FgYYJ)-L!Jt5!"5A1oihq;)2QI(Mrk:C2AQqQ_IGW3A;eL`(qL-.,PV>j0I`T[N(]]WXt9e6-VLQd6!SI.m`(Y0+$FXiF;I:s*.5YjXn3Vmn0<ON]6kN.6+G#][O6:d=\-BE:_5^uU&JDJ$X+_7oI+/B0&C'TSK;++Q7Elu5n@[=5[30)MCYUd)\F8Wp9ceUa<C8G.:&!otFDkba\s_GT\:0jVY/efAkt87\qQ6\Sl,cK!/3m*rTK2P:qS0@t.0.4Lrol%P(`k&RFjZBPTP3[E'>UF<KSNOFeA-M[l-^"C;U-oNUra09LtU_4YgF'HP+Q\o!-5<Gg4Nc89qu:Mh/@0UnU:fs"Qp3po8+k20H1!_27aNH;)J9^!h,66DV<D)0(BN=Y>UU?]N3SRD@1ECI3S8<QSO*G>+a+`,-JEp$u%`h(/TQ!-^$isb:d2`W.:Ac.d.B^CVrki%\@m,aO*4Cq(76O^L(!Qn,=PK2hB@U.T(Qs21mXR/Vhi5gb^t97<LuKKg[$7P5aZGIStRH'W8j4Ri%'T&4PjE[C1mLaT/Zosh\>)c+Bqg]L*!UW>8]OL\f%N'?'@UK)W-ILf!"hH<HPEY1WFL]FiC0gc3U4UVc(ISVKH1N?Win[?FrhN+h>6MUN=e;(N$S%,j5>!(*$#!AC1'MEZ]FWuH;ll>(nj-56&J4h$D^"LFh5=Fh/$Q%&.OW3f)`D_7a,Bl;&_+1QtP&\Da^PGB/g;[l<lj=6CdD.bX\N7KHt"!):`*JtcO]O3(FFrR'p(5tidBlcSk<GnLKpjNF6fm2)`k%QT5B%+EaZ.Mm9L"tE;j_Q,Y*[XhUP$$p(g-hgF7I'W8af%#@#k`WMB:`Q21VqfgJUCr/CBj"@CPIB-egD8h:qd+]52-.NbMnmtD=iJrcJ5`,`G:b3j+5+Aha?>2LI<cJYc7)DB>B-+`or37;R10SOl3!\PBoamHJ<l#Njshn9[prS!m<C0!.f4K"Up/a!SpPuE+Y(doYC2&U>&+kT0!ndlDUN>?W;,9+>e/gKUbJAkt)G:Go9.q*u(j[cokTmQ0qH#T!*-_j7jBm:jnNWl=(B2:7up2LZ"WgTY5\&73F2Z:]LIbXWB-oD9Di6UL@LpX`D$b-RlRscWBfSlGCbGPcr+&Nr'*]]QfH.7h/n'^^Pp!h[-W9]j'BYB;<FjUh)UF=U.4<JJYcQp,]4SAtLK>FMJm6G$qHlnD"O^*m\It)J7h=B;KSga$+<`6.k!p[VrTF"F0(aBWLmjM@<<C*sjDY'F@.E08i>VK["l*S/9Nc)Os(J!,]FdV4YElXHie0DBK.uDr&bq"JZiMRIG!r"2tV'9t59^(Au/g@39@JQlF[2dI#iiir1["aE9M^<jYKeLLK!/<NB2j;<[u^YW%U=HURDt;_PHt=LP%WNSIiQ`&JuD,Mp5Qhio12\0-pT8kB4/AH]*p+cr)nPoEE?9(Hg_K_a6/ZNod+Mo$c.5PJXEM+j8WMf.`e5%MlO`J+F5d!\8&u9rlch*p^NL"hE_MU4[%R:u)JASN-0Q,T=iQImQ(OisHiVaG&kfD1b8o&bt-H#@]A1[<a[PZRZ1NO2^o+,sXK78u\l/"eu3Fe78OYH))F0t-]'_tnpb%#FUAk_4^j*tX<0Yu3`hd,cCQC+;ae?'hEes$B##VuRD9h`:p`iV>ZLUoCDTTjG>9!c%G;ugN[%HT#,g(h-09eP%*g*R/EE>!-`(&kedE2ETDZm./J^1dZIbj#&^`$Em:Qn:tV"M7:gW<=1U@KY#alG)?%a\pA2\C3Pa!m[8$t^l:6YIQMgmB:Uc71_PRhbN>1!OpP8^GIGFH3Q/#`ObC.l?JKD6dkmrR6BHgWr`Q4FVl+p1OqJoJ7P<*dbbt!8AnV/4/gIh)3CK6C!i;&$Sn9>gepZQNUhq>OLj6MlrHU*aOWST05P+IZ%u$dUnE:%%-&QUf.gN)YPT;2dooLB0[:!aFRIo"d8<EH;K>0M(/fA+<lES0"ZM[GKg8+c/1l;Qcm:W318b$<qQl-LFP9=:CDX.&J'#ThK;d1N/]a@B"D]M6&8+:Ef:V><PA"@$qdQ'Pr?ti]0&ZS1E6BQ"7dWkt7D)KU&+pPG.;oc/ZYWjAhYjd6u*q>t9m&Poc9^co)/r+2(>pE9d"Z1%-4N<e8#1j0E.?7uQm%#d9;m!C6/F_5R8&#oIEcQqhRu;N,8b)I4h<lE"_XMV8a=h2+cJ@7g_8qL#<^p%pG?Lf7XNKmU/pNG4+,KmYoU,U#JFW06+Pltf!/V/6;[6h,>$7OS'%JP?=?D6\;h=8qZ'3afakf=b/P)_j\OBiAT-fPEQT76XRq[MnVS_j9gLrV:.;@Q8iCg,K7Y1;a8-[X":Vm)AL$B_b4SHa0Q>T:PRf3/"+Zj[!6k$<FWhuODp0L:]eTd[\.I"I3od@V/uq_o;PO.d1_m4"^KLJ)].#MJWo+V'Hq_DVt!IH-0$\Yiuf^TkY[iZQ($DG(cBn6%'5uX\_JEaBCQUuIqBRmg''tSFb5j`K`jLtUO]6h-W2pg:MKOTi'@aS%5)'dRntLY&Fu#k/%rpf7W)5g)KhssoNoUV@?i=RZ(jf[ck6m[VFMoF+0D5OAdp>T1*aOWCjBm;)[Fp]U<h?S^k'RYle94H3(F_+$ni:hS@lPu[n:bIMn3F^Zjj,/mFHS/[M>&&gaTG*Q213Aa]nPh003_V`H+a*UfT/c.S7HHpet717&i3,"l_gR)<k<1E<_MkR@X.POKGUa</=ZfSb,4!q]##(R%M7FfsAP)8pQ]FRc*95WerrPEL'cq#.`)WCS8J/!.cHqGQgPAapc9(;cqO(D!>TU%5k#$lN63nNi9PKFu):<i>bB:g!p3/iX12#9VE(X'BEri/+m_p4G]H`\EeTMT[7F(^BZU098MjE5+IOVM:]_!Wjdt.Xmu\b]aT0?kM@HB2[M-u_?'5XG5T,9="lf9dIoSA)s[[1u-mM?^W/(Oai-(j/=qoV5Ccg<45,S`>sM-Z<o\5`,uns?K[I6<SEg>f.E3A-.bA2R1VLH?qqX`n"7kt[iQhlfMISBTWBEbjKFq/!ogc.\G60K>4T?#`_3,k\<Y,Mm<aMq2L'3oaW%T0gT,2XWhX,!,#>%d@&I\>IAgg&-U'dq.KU>9@U;/;VRXu";Lq7,srl,''V(L&(IWjm-Qi#o-NZuZcM,B1e$Q8M$RnlDUE0]Mf5r)Ad0&gR,:-Q+!gsYb>'jN\KeIFg`B^k@2sLJ'0R9@,,As-(U<Gh2(q;!:39X[lD`hkD%LD9T^Vaqcfk@1:n_!k@%1%V.,FO<`@fODoiO]+2TWnpF;QHG$K3hOgkBe5LF"=sXRZ'&?MNjWL42:pDcB+A]8\%K29LB'o)4c%s*RmtQeNshE?9p:XLd9o!sC4DE":jm+aUP*3Pof0aq:jDF.$\Vmp$g'VEk-IIQQ'9VQ5"BDI>kXO)!Q);OJR*R)"W;i-VXbV-)fYU:3pgFk3\&`EDKNffJ:SCG[_P"Kn&!R+Sn"4Q>4<ao@A4HpI`*Ih$83+W'8V+pPBS1im$L#IiokkR0uB3gpu?(,AY)h,MgEQrGA;fsJ56h[:jng8Hp=sf"lRdD5"k]Zpb_AM(0EEY;i&f_^ARSP6F-_&Z*!,2[?5'Z9[':fE@.,jEU^^.DC]:(X]=-[q>o;?1;$;P@CFE5T:2n#@f;8HhQ49@.jL*b=in:T;:\P[dV'QuMZ33O3>9LS(UJoGgjo1_Qm4"soJ]]eE9`PEauO9l>iT8XM1Bgo<F4(n)_ln&>ZD?We2-%Uk'3Tck"Sit==?D;ub<iBRLO_.SDTXgZ>jgZKm\pE2J'594a[IE:G/ik:-JQOHS;T++.%p(d(kSt3TkA36sF.g"1a=X1ng#mp`+rg[`$f\d+Jgq-b,\=:+$G=$3,n65`HOsJ6S)olu,G/;fG3@W7@>s,ISWcEHlP5!hPjfHn:ts"\?sfr`[fkph;M[']=j1`;!16BG5-BJo%e$=AufdJeh(8fB]HP[UBDUkD!A=)!lmP^O3s9idZBd(lU5E'HjZJ!_pt(VV2_*lccL1p]>\_pIE-\u&!U94LuQahnS1&N[P[@5dY:#UTm%WnVr(hIc$sjoLBs[P);-eD1ha&=T<]q2DnE_-AuQd(SmY2e/Lh'9U:#.toi:_`>[^HE0/!8m@j<,+48s\=$"Ze_/f'LpF;4]/&nc:KAfkiJo#cnnRt_"qMFcu]dWK7f4:ot9/XJG(<hMa_P&jLL6gl#0*;WjN[l\t[O7>,]j)%ODpSkrSsuEV\`!iq`Su#s/-\e0ArhRtIMIh<K-Fh=\*Lfj'6A>biuKkWgSDpULnKGbD.7@eG`=/`fTF1na7EiZ<K`/9h60`0)H<4(2M!S-g8*J55jCiDB`6Bj#F#:JNTT!KI/ehTrpfcEgFTWNL&((iJASk1)T'WSIB+Q&><@^u.Z$5L3;"WJ,&*3Fdn5k<1%U*fNJbntWgse0qZ2=%G14*M,c]eB,2CF*3d'uZ^U1b-aO,GW'2^O\ool;7^VJoo`]:us*"n6`>9+Qd#&n&c!<6fEMmb'n]/MsQ`23T9O%aV^A8L020IN@,-[+Z1Q7Epp0FCs&tL(s\f7NTq!XP!Kph&;hP-A6cnSW:Q)G9ER_)q`A`05t\b[0:Firo]=>!a-j1H6E/0),R,UD#>$ZY8#TpeG)^u7o2Li.p9:f;\cDaIo2o[dj6aEk!qO2G=W9k?h(>&_pIh@,i-P6MK6)@Ad%Io;/0%T25q=hIt4FeW[3a9N*,^eS6MRgO;VUS<1@G-,V@+N#XV<25377Pq1_7HJ$5H<VIoa&OF>m__oe$uAMq'"@rLcFJFD-&sVVI5uS!JEq9QfC8'eqa>Ta*^*RF46,Wb^B?6V"45CT.H#Z"B26$n7Ik^XrKTX;5mg7ItcSK_F,U/1N"'bH3j"H$5_q[#<K0IOpSYT-(;!#KP$Utdg5eK.hV76I!3i6*7#H*`c512AeT^nZY3:Q(o(1Y_0gRQLTZi<`nWMlHblm^NF+&1ugR5,GT0+t-jlSe,MZ*!!bo\dn#&!7=t)\suLJR4*NSM;<^gKj*"_QEtB]Fd@O/EVcNLWR6_9dX*$h\<fnf$b#o&T5sY%kZFGA$Y9+p4f7IU*o7nV:Zhe8Ru^)</=HA4Le=>^M`YD"Wtpm'23ELA5*tbX7dPqL$Q96GdNR!3k@Uh_!WhPtB+g%h6[a"(].qFqVi]prZ=IYGHE6U;g,r#u6-=/LM4nbM5*5-'pCpZ"^t4VD'TkF4uK-o,gu!b%PGo@W+"IF@3jrV=-`Hs^\k&B#+!WK+H0QfgBH<_j"Ea@h'uN$3LA/uGObJLf+3I6lY:d1ujRod5;Xh-fIBg=H.W=C$"\\`bl6Vlr#/nc[Os-`,3;I=tGj:BkJpP%uM_9hS!C,7;sUJ!f`;6f_bfUTDT-&=G]d^T2B/<M!I<DtJARXfA/C6NF/sYn_%+!+A$ZHY2aLM'b^+R,j7!u=2ot/NiS"M7V)V[)3H:RARdVVFn\<dIo6=K!"XepgjL%$PmUIu(^e&-VT&=oRQ5ldn5Cm]:<*j+>U+eD^5mqbqk^KEH"l`03@d2MK<Bs:kUioF9%M]pOE@-Rd.i=9.0tON]SJ<qY_Z\g<!m.Ehe^7'da6"%6F@2Z_4BU]sdmJb?IW?,O\J,%B4O"aD:)4T&FPg*B%b3)EjWj,S*%f?n`V\^[cof$jkWc4bJ9/OeTP>NHKbauG>!SYmh#"+#^)b*N.IDdN;ZtP:$MY3"&#6B9U`t?K$eOKk3qI)?/IPSq=AT-gptNQ+;Y5)o"/SEe1og()H0C0oJlUs,B,q4-cQfEiU^*h_Gh/=pilkQHJutYq"k@?910pPCcG'Fjh2f&]$(h/uU#:7ktdTG/TcG"?[Hua]4EYeIoa`WngKW%B^X-s:PWM/j..R[a\>2c@nF]$/G3Hk/trh&k15^'#:tBod:ggBYjesk$>jrG10tTF-GQI#(c;_j&=_/f(>*pUm@A+h$3thWE8"]NW$1740k4fDboK`urr(CV05]7])l8Y`+gP__u#9m=EN1T$+c_iq5/K*ka+I+fA!D=`O2:EC]_gkfXoLt*ET6UVKS'NV\AK/r(9s=Q6P7c)U)Ce$Q[%$k5VFPYuipVV!jCU55#Cc3VVf(&Z6?l<GX2_Q-f6HOL>gjFq@7I(+QHM)IWhWOjmncqlC#f/WSAo70G:sM=aMXcJE[HT(;8e-7VuiorNI4,o7-A+]n9YWgn3?^ERI0(PO1AH.u-,&leH9mq=^)/#0Ndd<FZ;h+K5&#A^$Y?I<moE12<pGReVkCfV*W+0E>_5Oo<dl>+hN$67q$C;UTkgONs\rO>g&*Yn)q_:9]PVFT!uCF4Z/OtjUM[stsmeetoc!/&A"6jp@'t>`?qF">i`Q@uVrP$b>\%2s/fH),?p7M\Ps79=Qh4Amr2J&@<eca^qhI=Euc'R94c^5BB8!Rh$nQ!mtIt6\cN'PgQ2lQV8dCYOc@VtihWqMc(?8k@5m:'V',mfp:%iuU-!F:1nrBt3-s&]^2)+,ta.X7qZ9]Q;(m`T47.bI$q[OJn[6oS%Hao7*[<&n;/5%Vc>l'AHUgs'/YltNJCef1X37c*!BMsu^hW=UA[.lA_hJ96`RJG\=%fhkOt"]3,LN5<SfI.?;-""_7/$Ic"h'-LmmcpM/Wo.Mr!Ol!cH4Dc9tUI6"4s\iBX=n&mbRI0tG,79)`YrEd4osa'J63f=g;%<+DR1a0-kPcfOBdZ)geLOAN8HehO?---:!');1/8C*H\m\olo0Fpm\tsDIPqfD$SgLoUB:q7^(Y.,7`('U,ZV[h0E!e4rc@BksY#9U8@Q]!lVAei59+OCO!3b-(%g`aW?G5@][kK*W\MPH*V<%D>Na3!Y4:ielt74tMA1;-;b`!SthrLf7\">OQ>WM*)G7tlT45aR9,"->VJF$Nj<;nDtftq.nH,%R2E'iZUacPnRV:q1sX@Rs?0nN(X(1m<qcM9Z/.BDCf%P;=&h!kcS51G>Lb+"Q0p3'#or?NG&f@JkogYI)QMjL*l+D>DE+k.ph]EXKf1#>er;A6,j8ib9b'3MuNFoW86,e,'cO6=UGN'V[m',j[O5?/>UqKT$<D;gSU!`@bKadXfC.\L7iOHU:oBc4g*W4mh)25!VlL[^U9=S&n:p3:&aV@"-_qB*VYm@OK5a;#05!mV"X/qfAEBgK]aBPK5Z-:#BAp6'@q&Gtm4u/8$s.&aQ5k^Q^E,[B/5F\!])\oFnXMZ`u(#'^J\T8kG5S/PrkO;lDK/<*q[U_B;Jb]1O*Rqo58j`c2m9O%!OH2=lrcYl!q<FZuS3C,"^c31"b$"QZ8XABALY_DeJNBTV`Js/`^r(hrVWB9)L?SJC&!IP`*D`a1-Y\'(U4eJE[t$qf1T9:XW@=u7?dVE=E[/hC+*b`!O?4k=PMs(K7!?JiYNj&\kofND`Cq\H:QAd^Vc?_gKTi%ZLIbaAMjQ&,V2B+KWaNM#7m1[\?"rJ153`6G=;CRpfOr$B#MjK,tE+#&o[AUa5qbQoG"&.udYEF13N9,%qr69r&f[JG1E\cCJXp+n$X1)P)+oP8=&r'(Q71m_5b#&]6;1*b/_kI%Sq1:@m\#-jE6K,AI&X_E1'6P"u::C;k@\CT4SkL%[1s6]'uXu4eLfHbj=]dJS#B/V1/(P8VK2oJ_p%1VW4t]heR2-X`-F0UYu<&u.9n?n^)DF*Q@0BEt@U#Kda\W/9"hW-Nl:O;A"aC/c_DS6_e**MoCaH,CYaFZ7o?'7sAc-CrYCT&-05XmfT0'(4^6:bKe+Uu(X+._/s)lh_OPhq#Ct`6Ok^9e,tDVl$nO:nXDN14-N*?p/^WQJ2k\TE<'0B.fmit_*B*=ZFb(=_HPcg7eES_)fC(Pg';+Bth`gbc54KG8c"6fT#tY^1V"h<NIBf5ZuG2DgQ,4Z>Ir0V]V.h#C]cZXe%Q6lr[r'g:%@VfPI[Q;riCCA)/MY%PmMi+]+(gIe7fE?Upq`EnKHP:7M7#T`<H"6(;4CkR<:AXgHaDM9-jR=kG>Ag@o3-ZgA"Z.(Bn2g6S0A.5-Ou7%r"DHAL8XND&9%&b$1,'jDAg'hpNe"Cmh]#Z(KPP-isMd;_a$ek9SV;u>A3G=AB]iVM0h$G;+$D)X/I!d&ma<*,*KI!aKf_9$b+Y:oe$XZ1'R'BbY5GL*Y"_%]l$DVkUnnTS,U@DY"N3%EWp`oABm4dU$oAV*[bT60`i3N!-a(R8NJJn$6]pJf<)'a?Pc7M1+[$07TK?jq]]frWB*V%BU?A8Z'ceR^lBQgoTgrPZlYAZf5&Bos\!;pP$6[]OR14i6@L)us(m4cIA=/abB9s:FEV]3O,ja^R@F6KumGM1c2N#4sb[Mh<UrN;f=nZQ:(>@7h=kNrYVS+k'B`"*fe?WX`shM[H>7s&1/<a;:.+sH5+,520"m-XZle0^_uV2i"&p'3?_c$MM2%-U`6&kmO*`6uqLQ@Ze__Ro[WuDr[#-Ua2Q:$!EIS^Mq2j-6RJ_\7mg`S23lXO.fEk%tQ4t7IT'U>jZSq9P;@;-53jIDAbq#PlX%;[1P.3(RpY%^_X?QNWiqseUf^KO2pb[PjAnmGq<N[[;duVsBdJNYlGn0I4?+8U+9K]?Q_Bcm4#`ag_;,/4.8cHKl;C4BpNbq(V+s\oeuQe,X0@Ij:FXP<<&^#fd/#57P;';%DX:u]SSL\m6^s`4,1"3%/Ym_neRk*3&C[]N+*?$\7pLJoWP+F&L_qp7jS*!e+Y7$Oq:R2DQmg^mk9^1Y/.;i'W0o#AN]i0q7p8=fuLak2#]2:IMqU<#Gt;gde+nt$6r,&2I[V70L3g&CT\2r(hH2ZbTi4D+_F],7,IR6U`R)4rFP+RXB%;d9o$ZkjGA_B">o[<Q4W5c?C[L1>hd).Ah(L[$"*CnE3897Hfm:3,eNQJ6f(&IZTB*jBb&OJd5%J*Rus)R=c_>U,c'FcWtEY1hs#au.7+#iYQ03cnj?''g$a`[.+(!b((Gu`jGE&IQO?Di);mi-^6JZG=9_11_lT*jFW8`2#.FVBD7]]*j:nH%NH8Q+sZ!\4L7WM[`GO:O4mBP[@Ns+GBIauVg,1nZtr7JQQK`fGDJsb:=pY&`JPu[r_0u=2hkLPMd0h_Gdm8AL?KDsr]D%YdaiusYJi^UYKG2^6&V[P4?Lk='s.eHKHHZ<pB+T0;UP%(W&`uDi\IIuTtu[O@<btB-84q5T<%Ju^9#+(lioIm8`h3FpWI:.u/9H]9nL#&M_O%uqsR)8NhC:\n]>n_$N8kJ2r%[FG2#BgKRZ="7sl5K$$jg(p!)"ZbFr]PO+=;%.kC8sI\'><?Hd'Wf>IGE]YO6@+qCWH9jSdcd8NS]!8)XfUHNOR7heC-,,g&q#^A6])':@`pWK[HENjg34Nk4ZWZo3*M2e1LF9Qk_5?8RH;e>a76cMBcCcgqtEu8O<K>1-^jOMdD-gO@@eiX&U^=$m%2It?[BE@S>bN=76]r*@R>Yn\3;Va_jjhqCHf`%,M;:Q1%KMkioL`:YlqPh-ur4*96Hnj4pLQu'-C7A"HRp/N.SF2G0(uR#>%_/KDrE"siD^6r>k2ts4nftR@"^8#:j4-'+Tg2UMtJc&m1JU`kLAg.-NV.!jsqeG#7g!/4W`r](%@!1dBA#S)JrEj.=(DD:n\/[Fp;cs<\UgRXq"rS5GcqSrk%l0!92:)^rldtqq#fIY]#0TTN[uIY-.ShOJc[I?JP6Fg#2T+icrNH.D*^Q*pttkeQE[9=H$d]25Y:Z8#@Q/I.tD7Nl6AFnp0/n@!ri$]fC62a>K7QUUs=r[2p>jNT*D7/+Bk\fDtC8X7>Ro%Z,bd%A$+NP1gMt"Qq'@)*+!W#\-iRu=,QXThTZ4,3,LTJ27l<Qa-"$\'`S/,aT4.:48ML8gQc[b/50]OOGG=s6nW-Z)kBKdeK5W:50gET*E*.EXh/%uLFd@4?3u1V8jkm4ba<<LSlJ=p>N//7=amKWtr],m]\,#F>2\p4k7PYrlH`ZtQ\8Waq8I(c!e&,i"d:Ud\CMb4APC%u]WAA:f+IC'Y)BeZB(&2ZA5U@9nl@"?X`;*K".MY&Or;_q1^chtb[4iQZS9/U9b0Fo'8,,^m_,^fY.,%W7C@nGO,M=W-VnX09Oc0*@P"!upE[a[]Qh6f,<rdiuG]/deta\&B/9s#n%ma$iP5\IHbQH"_j&X`Xklh]]F#iXI!4_1b:2Ftno/:oQXACL\6pGfU$GIi2B*&=Klp/qg\-V<5`$giEN9%>QA5um\at_3Wp4sk*X;MhXUcsF\uVW)*QUM;mo8;uX]h?ugs_`shHVilKd&>u&XP04=p$+S_C=q.$eTmSK/BXLnU;$#r#JBdbCu.RtM'<q\/%W1%)N9-ckIBL01/Xha?!7"PBb_>O<'m,WbuK3^Q/>Ajq_mOCMV7WFWbt$t-,S-KuW%E+Vqb%s4$D,;Kqm"eYoTID1:8aqfoG)Q,fO"Yt#YQ]OR@f,!17Pc'$/5JOo>^]_3s[1-MQX<9EVV-XMjd&/MC)tC&DLTUAgrC]tY4Fp;Lq18Nuocc8hkEq>FULrV6qcm,ioE3Q$jr8R%+'KaQ$C3#1s`uN-R.u#/pAr8ZXV%M!-G'^(c&$J.clf&j+A>$d3hP4^mN5nne^4gq>VRu1M#k-Q>*GKc7[p(=/[S:m>,>@Lnquk!g*OWoE3]Enh:0S:buV*"D5"QgVmIIJK0npA4oc:)/>fu0o-K12I)&&OuksFRuXdK&^4bomZJY>7LUI,nb`oA5mE5>Ya<4tjdgHEHcSkL$e_MID+H)Frj5i0%X\e0j6Qjn>t[-)rO/-*X>D:PP$V_h@D>Nqol4Ipi!.!MS!t<ns,"h"kUq4+l8FQr[;?1,$P;%N!knqtfh":1j8KK`uWC^\AKFKW!;U[:IQGcn!2+oJ_*rq_G3K%]P;M3\lXXHkG(YFLo#^tF0^t&#-Yjr@??QuH](X(4E:O5p).,mKdH*#!%IgE]P$A97A1FZcX.0W*d/DON=Ppr)8e\G/1^\*rg;#h4<<Bm@P=bu>DVMagDb8^LD#-LJ[qK@K)M.qZJ^;@:;Or5t%<a"9UFneI!M3i[WKN"u%d$g:a&DWpX\"'h/3#6R9!/^Ik6+(kA?l-a*8?7#n[TI&C$?7hfe(=N9]k>P\?[I/54uT/U5PQBOFf."p=kV!hLXl]#F5O#XP#4f^*)h!jbj>M[fF0"+$pgBob[['uo'Ng47'.0B(UL=tYV?!(P)auBM@r2a*iM'ue1^e@rQ>E].65Q>_S4G'0pZjokUMON[#Vj^:^G#<Z?XGFWE\)Gle4ah\.l(PHNUT+8(YUSP$O;ZPlu<FD.89%](Pt@:rjfd:PIr)]%*=_Z?k)8JKT2VTgr!K[apr)*"\q0L<ODZ'bRFtBGQR.3J`ucij9TJ'Me+^Xc=feJ0sp&a.@lI@b`J))o*IqjCWS%aHa#nRg4-2o7+*!@(5tY-bseIn/4NqpeMg;A>6_5):khn4#Ki+n7qD!<5G_WXKt21'5(iTo.n.hk],>ZKC4pEq:e-WF\XnuY+(WWqBFRFrr@.aU5V3I1m4P=,;dkde[;Q2,CKWjSQ@SAf-</M.t#%)0/+KFM$&EDbGHel_?tJm74XK8n4-.DAgd&q,]cH7CGXZ(Y2M-P.Kg_'?^BZrfuK'X<_t5]%OEsZY`4hQf0Y/`Y@/27R>`=:al2&!79fMeCrf.W:KNmF._H)j(/8.RQEG9,:T8jX3!AGUHJU[Y/eJO4egj^Rd7![@Gr!gb24pQ_8Lo6m*&GjCT,ni'^Vf`%=gk4j*!K3.-Q`m:AMb3p#NJo)7?CuN<K3`YW&7#aqSC:O>U5>NGQP'iWSYj7TLa`I:XH#/o)h[=\s-tI/c.FucM<4Ll_^LMl,%1Q6f62+l<SXf1"AhE)'FH/`N[tY6lgSt^,ZXe[,fdd1pK\246m)lWe17q#Q<c:FNWkeBS-:dD"5(o[.,fEF"#^ds38tQ-Z)D:,C7LuucoLFduD4&_h`NF\f1mrI"mNkXpOo]bGst9MGeP?Dj:Z_1qj-C?Mu!Mf`BNA<cXgF_Zj&I:@o<i)b^FtNl4:68Y,9S14N"+L(SQWL>u"2ET<F$eD?&mu<m4)j@si.bRH<X^AH$%=eJq\E'q)Js9ca-QS7)1qQ-BWN8QT[4ll].c*E7TNWV%n)C+PkGg!.1-nK/mm^gH>"8n^.d*!;%OTFdSq`&7!K&n/`JWZEa2uUpl,SZ'gBLD2$%E*lEsoAk,upqfP1u6&^Zh@^<Djm[P&KF[R_(+E1'5lk8drSUTR?[5-]njtLoP5iFrPOP#WT'q,,PU:_<C[;P5ClLld5E7gC=<T]LNj\6OU]`2#RTK%F@Z`6-06l!'Tf]:$OlL*CkZk%<6j<n17sbZ?+4>FY.]=^p"#gC#:[Q5I-E\6%j0mtasW*>,)k,ilP"fjZ0KUP>R#[D"oDF/h%PbQp>!2a`C4:&@Mm["BjM:Q7-)7L$'S'rWgrJNd!a1*Rn"'Eg]goN1h.7!RBDrPTRR>R#1Q2hs%es50.4-5j(F%.BgiFST=7J&AZO58=CFgciYLoO97%EGMn(]l>/R"j>u13%[;h4)9DUPGKPBTZo*^HnYJJ];O,s-`480$"5.F\05n%^0'$9CaGP?cKl'eUV"/.d_'rq;4TuiQ@7]uT,G-K<."FGQp$.X,8%tp2Np6oC>lC-4D!,>,2YSe-`3A5_>j#_RMgn.R%XhAbC`?$gTDQDhPn!_b6rISH#b143QNq.[NWf-S]6N)GRgZ`Jp8Q,C[`QI<QD+b[8kb0TODsRp:"q0!+:p@qU6*^E@O_[B`V=^p?Gs&SR\PKoVpIMd#KK5+0FXooAH2I`[:)%pk*A"Q%_&L8HnNLN,`'gKql3#PJ+X8=(UbZa83FUAMWiY+X&;t7EQ`D6@&F"ao+Ec_Ke[>TLk<7]!lXa\KGUnP;6gDb_nT,^[b-V-C-^;.ZZ/)r1t15/"$a]5qjD<"CGBeN@aa<'4_1HL`C=V\CVi72X34iOT4Os_L8$GS-*'Wj>?m=<)19H+$=hMKEspk8TG&!1ZZ\R=54C#\MsX="RUM+4W;kGVqAbRgl/l.Xj`?rHclKkfCYSHVT+FT=@$=2H11?%d>OLlRXi#kFE@&;0k:S&b<^t]qakDt>ci)g9D*i&>MnID;+m*8lf^5G:QuSm]-=e\K^'$>>`%%mi::+K1F+<WgTE!LAZ1ij%#6"e\U>9YD4W9)3&"BM-3K-4OAV#s!\5N,D+'a`:IQ*G/3VB1Bt\,Q^=dJq#/q_0:[YIZRLRW`OSf%uAMb<4AI`ng2QEGug;`r2c?(tAbCi.Yu+D!NGH$X?Pamu7,>rbA;o4h0*ha7;!YjFZrA[!F[h*i%B:f6R[`/%;ZRo0X1W]\CT&E:TC+OO,&0Qc$Wi3cV="cI[cV`DU>Xs\]ejo20VcO#(RGl"[B9,r$DdfO,#XXDW$NK2n3C`u"I4peg06j)0)/3&=l3/!f60P'j3^P!b_PW3$8&u92nH]E'M+!dc2(5*T@),E![aqc'@YTn039D*=CH#u3fbU/p4%<LjWptB$Dm,ta)?(?Jc9<pZ"3Q1p)V&.Lpr<QFo="2$rGeuh;T/N)c=d]EJ3+l)XEN<m-iLWiJf?cJtVR,o\SuJ;!PP'Eg66fn"uB8EqM,ZI),S;K3-`-E2ohgiqW2)faUR!\0qXr"\,?S=pFoucXe0/Q1hY)_:!dYi!=a2QW_%SE4;W.R`N$KcrG/nZL?/YYtXe50ou/nHQe8%ZOMa-q8!#Y///0dgXm9rA"uY;mKKD:>U;Yc9RI<RZR%;6'mNk*smE'Qnp>S-N#l]&YCDn%i&d'-oA@(]IUPRrb#6d8iuH"_.T6GS#/qW]FIIDL;-C??ug5mNcu:F"dj4SMW&f(dc'OG4<omQLSOJr6'JNu2\h8P9b[o1/7@\E-7Vb%>#nEgFZM\;Rae()jeh+?/D9`oDq5K5gI06k#XA!=M\QCm<qLoIV+-)7,.CGd5!XH3E=>?\$>gbb;Puu82l^G>L<`\VQ$k,"j$A89>^Q;]q"S%,fKEQ'L#7*EP_Xs;9pum/lA/2!5U1lp.L@kk-qL-qJE^K1VtAaKR[Ii,,a=?W5CrCOf^Mjs;m.6-29jK?P(E.[YEaWT"]"Pbi$O-S;T!btOa#UO<7,\2aP^Cn9UX)lC?\kp9d<;t)nR9%N8t5^o<Ukk8F!G5$M'WOU'33C%LC_8_QGksW=NCftZU\4W<N?Io/4*tT";A##cXPI=kM`./dRoakhbAS,s_m`N=74g>;8M2[V)CdqX56ifhfN6Ma3Xbq?VZ!M:)JHSD)5\2nVRbeG2\'H8hHI>EH52`8n9]B^kkS+Ie'/jOkO%m/MHW/@PaDMcVK8)@j09)k0gg(7ff0-,CS>V*(d@sG;-u1m_86hiQk+;9<iq'/hZaLOp,(BljWD/'=+5t$%XGQRbI$1PL1d?R@-UfGm4#M3.=^=d.!iTNnABBHo9(oMiirlgK=k$29#%IlkmD-buS;Y,>I.WecZB+\o,rjimJ<Z>IPf+r&/Au"ju1bT+I?RXa#s5\PbMb,=qggRArp#0m3Hjg-0!$S`n>OC>1;$JaE*"Q>]A7fPhli+5o,uC^8P',=eZsDM,S<M\f>d@n82,4E[4[CACkXoeiT;;*kq4No(:9-r]s?-0Crc<PVb%jEJ%dmN%_<]6E/^W4L<Q2#I^o3p?%"iMJ8$KgO[?=G`+>Gq$a4HJMC@b_Q;OrOMd/&a+]_W#em>(j.b/Y[0-VHRs(oA$SC?XGHUct_.]e5i4`q`gn$LhF%<GkO5kAc'L_Hnc-/oX0B=a<4s)m".b[puh-7',i"Gmo&0KRP0gVb3G-oO6FM_DIe"%$W>K_m>TW#r7b(ZR/Dll82;7Nb]W(1TA#S*%;EN6)F*)I[ZO%g6D5n9SXOP(4.C;1g+RVIX4,8JMk&$lb`(lt04R@@3]39&!kGW3Y="reL9=?'%r[#f&'W,4sdu'3/g<L/9)mmA4,`O2E%si?O#rR)+b&VYI$bQPDid<hg6=o*(b1Xq3ZNF`d(K'Tf^8;R%@I8KBDR#CN%ph:Y]_N,Te-'29J$%*3'A/DlZ$KHL',r'8EFh=5E<*"a=8)C=j:j!C<Qr3)[>ZueC;9M?GOXbnqFb&bX`1MfD;QHTBDam`7i@^Yd-1%.5O^#D]KfP:Xf,7%KjG[9]PHD$&8PU]:dlZZdFDMgPaf7<kIM`B5cI@dJq[>nk2OSJ0>4W7tjM$0/6TYo(>U8-A3j4eAJDgk99"<J6]o`h:@;&Se"r'rbI@[4iEq+<,RCd7*os@T-4NhT&AW?+1rB;VEnJ=?[,7b+N-R,nXL/Ho?>?RrKC=<?/ro@dVH@k;^p_>kAFWAs=)"k!X[+P#t=;<--AnbIdn929`5A>WlGMk*<j]:F7)uZJGSO/[sPcpe_%[S%5fp+s>ZI!1OTr<eq7NY3BARM&'P^MQ>Cb-l4Q5Hh[i1ppTbI6CP]]i4F[u<&s62^_c@0RC#Premj="-K?J\J_ff/I-LOLbH"JC=]N'2@<PZH65rP)'11f!Tg>m:CME"c3`SM<>@Tp3sc1Uhe_?6e$6r(V:OXnBM45;WoW=)U+_!M@>nYuV\iI*InPYn4]-b,98Q2F<ki9N>D:GBIT<Wid`_\;VE"=)fq"_BJiCG"Z8P:!,t/hU+Wi:Z@Pk9XL=;P[X0[/'gF!([6#Bl;kM6HE\P")#3htlhfNRUa`b3BD(@"'D7!UY\UW#*-eUP@MFC4@9,]Uj>dicY2Q&Ru#]&_6lJ]4G6J`"gOI[FI.fF:b1li?(-AKd"4gn%57;&(g5?,#Rnnaj#W*n(l2%Mu&tgR^!dX%VdFXO2pP.%V*\>T0S(*nj+LT38ZKpP:5+OMOgfX7:=JB:l\EruaAi:]Ma-8CcSk\*aO#bQhYj27"lH9M-R`,`,#0KpY8^A*5aX>lX7']/V/+FU_HU35=<g%R1q#AO&0gjK0_I0OtuD:HhCWHF=72%rS\ue;qEgcRWr#]rhT0cCN)@R/>Qt+hdK#=YsV_!K("#)'YpX*f]BKrpL>@NaQLoAGB`jiN@"u9U5-I(C]mT(I&%;B+d.G)rlqG.(E[\WH9`Q9<aem!sjd9d*UT"l(_>eD&)[UP"#&eIX-:!%ik;;i)(+pb?Dbb->[pbtU7:Xg&Je_;^fNEdNXGuu&(=-2j0n"Zh$.URXal7e;pK/eoLE*oQ[!XB9/ZtNs$3q6.q*(6AnG=/Kl5/,36n*58/mT)_MS4We>>e=)^b-?35W-]Zc#p0kt@c*bQUtQpaRAaAI^5XKj`qIT*<`UWdH(s1%l/so015`$p<g5'Nf*K`"pJ'UH$nLeOrG$`%%BF0gEo:L5'Hb?d)9WR;pBfX*N=2B]DHU9XRB;WJXZJCPWK]^T)o7_:SHuPe54t,q,GlqS]4:_0*:cA_INU+K4!C,KREKG=J=`65>&hB<u/KTG=h%^5(S;2XOZk"gS`S^d^8=Li2q-h;H/*@1O98@rnVrsa>Itr).j[*5:9ZWfgo6,\(]Q5WS(ok#"\I==Bc5SdXMV/uZ@ft_5p3>KS.`?<d;lKP))b$)[sa:H"Tc.rZOZP6V$:!tA#uRk.!:<QB43O!nWb5ZR-?&k%bC2EXgo'(-liVqr]DY3,6/,;s`!p<fIm7EKtfuUCK<:pGCgqK9ou;#_r!^-0^pfR\[]cXP6E?ee3-$t&HNJG2hNKE*(:NM/!5Kso`2\U*uh-WD1sPX#\1^Hs8>"JnJs.J.)q6jL^<K>k2pUK+8kij3,G/SmC]Yp*oE1?p5U\$>&f7MB7<0X<tCON8<PC/+P>:@Y#8PP/-B9rNU;mOA;Cp1o0+4X$@kj1RR;^(4fo,uVLVYZ+r2tEY/F<-IHc,M6%3EJfBphtZ$rk/_kgb9?ff+#D.aJR!+8;[(M83ZJP%.K%ZnGgiF[S?eDkfM/KQn"rX[lYoUknQ<*o"0IFIGt\L[O$B+\6!(MSU04W<8p[g\I0_V\iY!L)%PrECkc&OON`I!"U_Q'B0f0MpXLOW_bZK*;;]HqU=W)(0OMn(4_D9;e<QkRA=8N&WBgIEmO@rcFgL7\p]]"cNk%4&;N_6I"e!/6'IOtAbh3id@+lN,*5*6(=Wl^]L==H>(2l">*?kM<,6F42R;&+g=1U3O;+,/l&BK[)-Vf2d(n,crhh`2*I8Z_R(j:4LhP$MJ]b3_[i:9'lg:Xl@AZ,g[#WFIXhdP'#DY5?X^l7Vi)-6RlH%r'KTc!m<5>qBD>V9Qf([\C0*n-*<9]p?V;g^Ip\Pk/Q2k"1Emhj%o(6uS+V6a7,'b"mu?mI+\4>/+X`jsSqc:=BZ$rI2jr)#+/I\-N`2/6L&TW?BJXBIj0\RW0=Ig8T/)Kr\9sVU.0Ej^ToDVfrsa-b@c&Y^/GS4(kZj=1PtmA+sns/=WWD+cgZZo9L#I$qoqZS>aJ1p)!Gkm4q4G0c5U]JTEO'(]qG48t3O$lR>jom`*]-VZo+/\Ei>.qo9eRPh#<Nq@$d=77>UO?>Sbk\TZ/cS.\uk@h@a7bt;cIdC'T&Uk_Hhi`p<<uL/gVqPnhap^k6J!#IEIJ_9;lUKDnL6'j_B-gmLRs9^MbJ9>Lk0>jr/!Juu")t%3t)kF.ik+l,H<Lp:FtE7m<qnZ_I=Tqoa19_^"H05Z>N@;Db\958^]&J"'8sfB4Xj[E)/8:4%iH\tS9[$nVbNID<k\BA6-heb=*c:O-$06<#^0m#Fc06Z]O)Xch1J^]fHmD\+`>6HaJ!\]82m24P[7a&uOM`js%EJ#^_jR6j!N1Nmq`S"qU'6V\hKi\bcIf&@_"iI%Bt9JCZF4$GPm!o)5YpZZ=fspmj)"$#@`M-.PQi1qY9/NnB"WBAF-,[K&1J((!1,f>GSHlso$W@a+WYM48YTD,p=YW3t4pCtqiXE#2iT95mQi<.h1o#s9k\u'L16H:j+R4Fd/RRgoMTRFRQ$JBtQaBL+B%"s7HG(\;$Q=P+ue^NdWRhbs6aP.dJR5_8!770NVf/%.L7UeH^h\c.asDa8mFr0\Ws0ii)W1TXdt^jO(PZ0"J;&<?M_4'6l>FYC]Br[6RI_?5k>Q4J4Naad^u7,U]YqJaQCMES%@NeaoFntMrg/!0T/h?W&u(4Y/s@N1@qq,U[&Nt8+@gDSrXbf#!"(hlBI%NDO,tThIhL7&J4eF]%mWMT"F*+o7.HG5DgMESupZ+Cg^-[L#`/Vq!BQ4;ji2Z9H1A?"8J^d_^+KB_u0BdP2%3LYR:%qqAE03o7];h%Z!%*66+mOF%9<YjL5o$>b;^ulihm^@"nCtKMndB=h$[Bg4u[<K7n)3EIA,IR<ekNn#Ad<2Ijr!nhZE;*/qr$+rhUD>Pa,F>!8mk_A,M-c2fb(1pKi`aiD\=Z?=nAik7+oSO'!QUtb>_>B3bS@^*-2R>(F6LVFZ/%p"ld9L^mekT2$t>*]V8i$q<So`na`"9IS9_r#K.aLuMcP'2Lb8tfbGp9P*+06MCXA&E<Cs(8HsFPJoce'mK#:YH1"X[X,^UG!nHCOZrVGY0C[7[I\TQE;iVkV]5])iUtc*_Wd)(eg,uarS0dt1kdHl.7feX#kuiW;_qR_lcact.H;ij."8cmQ_mX!]"h2G-[,F!qMo7p/+c)X$WINn<3)j'VgT)?R-]Y9oN/r^:LFMUEADP#]SS&luMA<SIi`*7>8T"hWAZi$.K4LKN/!\.>H87&M28>'\"Kf@CZ6W_!^5.+gO2)E*+n2k4-G4+aWHValO*pcpNcp(Oe0m\>[u_/Ob<s:b^48E5U;H@!4oTPt4oPTVD#.C\1dscI_+Sb+,5J:4HL;i`i2Y$pj]Q.C2e`l-0`f:prO?6NGI4JZYnoZiB1&.#N=k(!DK(3pUT[:.4LRBilUfY,N9XFc6!k^QTt1.97gB*6i7"7Jij;QJ\3UU%2p[4m=Q0oSN[*MsN<A7q*-W4ZtgAZ3/kGabZ&TM5[t?Gr9DL0@cVheNgF5uHU:(QP$kb(CgG^g\8>L"=.I=5]pme`K2)8";o3NX%n=oEq45f$O1A'n<h0gk'[%2W=-oIlo^(iH%&j"`99j%@t][KjW2rl,V_'aMn@]Xn?W##Un/cB!1;[!:Ssbhi,p][D!7ge^[*gHA(lRA:;64-lCil\%N[u(JqDc7uD,T_kfs'56Xt+Z[kfk2-Y!IuI!5J@Oe>uo^Xg&,DcALJ3Psd74Z;B95B6kG=(Ir^N"KV7>^,X%Cu#B6d0SX<15,eY:ZhR2hquaGEUWToicr:nG=t%2;M+#3KADh4N<K$<G_GV;Y,PgS906ftpNRNEVf['FSJad].F&Z/",66GPe\us,E@!J^koVO9LMLcuBEdM%n("@!0Bl=(kTSM4"\QPuR>HlR8n@o?!GjBt_pg;,"rnV:CB*mnA14X!b:<.@fu7R_OHDf2fI/*ZecV.V=blS1IT8Y/EMD;:PL@ptoVgSJrSU8kDY75-K)`(F9s2e>G=bL$-AmPh%k(qDp1N)QCW&DanC/?K#[CY;@SujZu5m.#(AR0NfOH9dNi("NGI+)4%AlWHhee^AR_*]"ePW))p!QlWEi'3T?lPHq@8R9+@'UV]3SE"n0;rDW=3\"1c42#<E=6ks:AV$I2d@u2)UG$EW=]g.]aUMjC>)<jZYp]`ik-!:"l>^G%]$_j]=73uZs>g^skk@UU()bDEkam[jRZ1WO"l3$V,N<8S5Nh0ADKu*Q5Z54a.i%e'Z'RZ,ckr:qEtr1s-TZ\ltm]J;OSSFeAnHG3jI<HB9]4lF[gXJ^)*`9g?<:f.M=^*SE4CZ@VJ$-=a"U-7%%NZIVOc3]QTDPec-U:Hd0uS(C1q1uir1lfl1L6'kN(R(P=QtCS2Gg?JTK)0q1>FuHB/DnNc1rBMB$1Y@nB"(`!."V_4ZP%eZW/]pWCEAK#=Z99Qk9![8p]LK:X#LQ9Nm/.<[mHsh'fbqQU68#ep!b:ooJU^[K<S.%6,cf#PF_IBkTo:S,$pU,tS^XX)J>-tb^kgd-crg*Ru`=P6!O=6Ge?&&6Qkl$U!$;j0'9i6&O3!mZ*Tr"iE]D7bs`ibJ8>KNHO".#$!-WKgu]kk2^"e@$Z5"_7A8D2.E#&oa_r(h*6#BC88K:=QJ/bAN0.EAc+t8&cI;uG@A8b+8(L7#(r(p.)l;)sqSFlisXP=6O")i5#ZICRkOELFp7YHUEcU?G$>c!^Vhi3>+6k*h@jgNlq;q_"1dn[BdnBG06ZWa(hPho#)>gI.5V_e7ER$G'BtGYD.VHS%o\\)6+%J)U?Y[pdMjB:'fhFb!e.\pV"EN]J*^7uRJmnjN%T,9fKEVH/f/J?@S2][k:M*fC]M=XMI\Ya/@I2Q=f!)_T=^4mujt(Yn9JS+./b>bEL3jHR7-1/&J+M4sLX,//usXHqnNYMIV/u\7N@';j]2G+%@a!rm@6^;P:aihD:+AQ,-DTM_\Ru,(1Ss6Ku+C!IOkSeJ=Q-s*XH_('7u_;lA$?@'hb$dqZY_i.-PEHV?+p#rMqs/U4[d"G24S40f#n'aG3pJF_I!E_dY&Z]X*.q/2j'+)Fk0i^lKhQ1?^FLUaUJIlcl8n2UHB*r@$"$`<-)6q'_u!9aqUR/5klX/3S0X"_FE8#o;]`Z3K(A._D:_=mT'.]`@hNhUZh9hp-@t%c@X.mR"tnK-W??4I$I;$'8b(8Gu"O%YH`EC'pL7-D5Y-qTed'Z\@."!i$W8<V=>9IHL5\9!*Rf@J()&L(8+;3l`ff><_l.r6"X<4isM&j>]Z!LaiFY$H4Pka+]q7i4<aIb#lU<TWnjH<ekXf0)&ZsB/2IFr,Z\<rtn>a]l(K')X)dI<q^.cg"S:%]r[tfGue^$kBZ,%ZC.\?[Eq!4T1]ic%Ln=$jc]uKg%S"sc(1`AjQhmI-+:d"E<HN4&TQqa!PW"Yq`6H[QrPg0&P93ZV_c7tT)a30p=b^_-q4.S@RP5^/U4_2b^VZ.UQl*u&Fl6L_=Mc3f\U31)N!n3u.+\ila\L>uYh4UHT7QdT<T#tP4i<hW$)TogeMjO$*f)bb'(SEZ9fn[O>q=F(FNdG#!@stpk_^PS)sb3J1Sn`U^a?>B0\"?K7a&)Z;.V)"^@3J6ET32[UMR"SL!RjZmo56lt+p,g)l:K_638WX(,P05cQaE30\u!'Ec%cL]-ag[7DeiU)W;SEm]+SKo2GhIVg`(9tV6nrgcS_bQ3"63S-b++D5;OcJiKfaHp!IEi5DdOCHGCq6;aL3V$u^a,fJgAdCq*JM;\0;\KRHNo",ZZ-t0S+cPF?f071c/>$Tj)Ad8sP#RIS@s,db<UZ.f7QX_ZUCnF,oZYmn\[(g__Vu@C4,0mH\c+1eO$ofRkKGW5E[295u7YS;\Qke#5jV4VTH1;FRH%NC^YaW1B=B?na_2u#kXNOYT4!>dH9%gkL$Cd&WQjNOPGkJ#W(g"DrBBj!djBB>2lAWrZJ"'a%Ac7I"SaS8o0n0-]-A\+7ft?2/.5[0D:-1E-I0-p,%7_S$ZnXu"m=1B.gK]RHW(,fM0Lml<kpQct,/d9B(l"9'1OWaPdj]XPg#?_4g)M_'-o+W"[[$>P+%CPatUi#=s@6f+%";8iZ9[EZ,1ma-f,![E$mBj1=JQ=XcadW32R?'iEg*V=T)!^U7XoUX$Egmk2$o,t\BpRhYJ4MGaF"R>daWG0_8f-[maWM$B9AW2cQ9h_A>)%EdE]u[0Qa*.C'r.:c;OpP3#`<"0n:]HiVWkUs(F%LU66eD-&s+D-s@a_(+-`nu`0YQ?=U0D>NOEjP:O^(\ZCFFKhYC,Qq2e5R$C\AS;>JFOL`@eU"<1]3X0LXW1k]2@a^"f-13T5FCFY@9or-iqGqh"KK1N%_P=Nh$[ZZiR*XWrAofgL%`a?uNM:qbskQA\-IF+88j8:HS9fd2pP==ZQ)F%PZCn&tjk;4ANm8)NU7,o^ir5a_-O5@6/-#5!RK3D^<UU+6YbGPb=iOd<d+K4U'5-9Ce8D]402ei>Bj.W;79oS%u35Dofun>q78Ndu6Jb;m`1@0eoYUt1"O6KX`kGQ)QMhNn*'JpT(S%5md.2V9-bCUi1!m'Q0rBJa<-e\+$A!Q[_=__@$!>9pr"601&cWYTC7d;u"=q:c)MQ%Pnm4I<fnZa<R#>;UhbY:&DEg[rDdU9)]J:=CtDrVdJ$C0/40:7lT29NRQu=5TIUf_-^Hpf+;:mE$SD4((J#lR3c#g[S3pnrntnAPjfoV!f^-shP=WLXdtX8Z%B?6DNJ.Sa`'!7F$g544V22ih9U!qfA:.MgDg!:J][dGRBk@Jo4^d.ck,]BZJ?JsMccP@rKHP!3/5'mV:.P'60/]NHACjBJWM=lL"N$ojQna(uSl!Eb'@`@Nrc>B:Ve.C\T59CoX18Rtg8P^6O]r(]Mp-t!aK54N8IE7%NU^W3d\eaJo@@UO5m\.t46Kn^/G=p$38Da(;8%</:Qmm^>;.-T!gnE(-sOS^[gc\qW_/$i['dF45I5t.<)G:/P'!N8uGZ?t,7Gr+^#4o<C0.q^B&@li\$?kWLQ=n[:7NV:FMB<CoM1+P&d5GL+KD&sFPiMS^kg0#K;2lB*0=hA1s#+Ofo/AZN0FaRqKjm@^MmiHPJQEp1=&=u*mXM?r$Rp*:aL(ZKTn?Kk_`%Z0BsJ5MkT%%/`@k/8r)Mn^0BpLrN\W0Cc1Eu)1BAVj9+*gm\>4JTM\:\18g0<Q%PQ3H\KEB"1Uu]MGAu3+B'@5gW)9C5MbUE!2"%kJf,6EDFA9p7IRkt"Qe%bRPVDiIt9(OZLC5I*/Q?*Ui_-f=QV/lnu-.oh%&FeqE0$9.X?>BFTM&S,COF[Lbu@d$I%_L[jipl*O260U$qCWhIp15e&($c^>qCsKXbUcG;.IJkn%c;ubIB+0?=`g61lj(\VnZIDeX<c/eGM\'Qh0R_8M5Pj8b\\c`K9jOlmd:.k&H%en[qJ!5<GDG8<t*WoP+_VMDsn;;tQ$;qr:JX>5]LPGZL*2O4PQ&.tmkO?Z0*dfIglSb@B/:52qS'&`-FXS/cQmW2tio,FXTb-`$t+3jZ`eA9lM'\n+"<V>Huoah`-lise%@@\QW\=-WIo-__h4NJ&-Wj]i&)AXJVhaFGJ.rb\05#JWae8ikDcg*&#5@jX[H,N$1`bN/):3.q7=^l#,mkmQbmlL4)<%[\_Brms87`GgXLX=Gs6[lQab0=>$Cfd`U`n'A?k&[p^j8'c\Qep#Qo;Tc`];SJ[8tQIq8L=m$\S"bt\'C+<!p`&*OWB@SSYZboi:rAcP$%<pbcnEU3HHfm;U/(j/P]3"IX@.ETdal&.if^_*.IM_R0FW`(f\.cO_3n=eXL6!#4`sJFrJK=>`i[':)T2'a"d^F&teZ,clZtgZ,-Z[W59"F!?/"90U;:ih56%lMu4t'I+Z95/BL^63W#nK!q#kH#6MIe2bq(&XQ,rK%-[P!>L^0gC<lW2SeS%<R6W[FT7V8K^)aAN3bj/tOujnr`OYgLFK99=,p#5VZT_Y\q7=HPehsb(<EH&KCYn*NmD:]djEp_=`i5#9lh&4pt(H%U^5LR.$6>2d`OCWtQ[[.-=AL[k08'[?N$R7QGSA7=U&Z5iRi)(DfVa3aqH?0:5EK$*9R.A&nb?V?]%.?Uk(]F!GXYUBt(mSPT+;`b"fZ4HS/D@e^V[5\26Dt9TH/&tmA$XLTGV2H/)i0(M-/9If[!X[$pcIIAoY2t881`W.BoTtt?(1qdUkQR;FRXbG-B+YPa%D(#62*`>aN9ReKWpS(^:dYfKU<g@9`7U36t&C5lEtJUG`[a9G.t?"%GCN<296`lV>]<]D:WINM^24NYm:RDcme<B\`<If1)IbrIt>8.6J=Bs/3u&F%XBZj1AMV4>FL7++Lp&TDpLE@<u%\lU=6^VRt['JkIO,a!u2hA(22L7M\Dr^1W17a(B]BQ*5FmkNMqCO5%"cCKi6m/@c9;Ijr>ot4b_K&041Xg/EU=4PMUq\M*G2&]I!#"nDm9/@Dm""MR"\E%@a#VH>KnE^\q@K)JmFh8+dbq\F)cok]^Vu0&eW.DMn-hapi/tI=)!A4[5<`:6KNHV`uk)"UM1.kN@7d#VEL135utJrAjU$&i;GbQYcf%cZ!VBsYYWGTS8s1jr]Q9.-5Sp8s2_RVZ(Di+#&tIQahNPe'!aj[7f]o'=iW`D124S=7\#=MMY*(lKYpXUT(T%C`ecks<HfI".n(M)L(ahX-k+GF8k\#=1Fb%%A1'tK>4MV?7ALQ9g[G]Cg$Rh'?FC&F>'?Ep's%AURfA:fQRDEX2-p9[TT$iQ)cd@^-Z1`tsSbg*kEWn8-Jpk)f)3%1&,]5UOe=9bM?5n4E+hO[C&-tC"Y=C(Cu$qXpN%Xn)sI!_:H@ti-o0i,.+6PBr.GE%VV:SFB@Y>kfYb<$D-p@e%j!.a'gH0,GbI1DsaQp-%nb2P#_=)S5?`i/A9hns8VC<T&\k;W`o>cV5a;%*WrUGRR7K`_8?!)EeRFu'h=*[#'GH]+d&n&!S?f_#07;c,Zj=V7I9raB"ODAWXtI`[XdQdcGG4eiK_BOgV?;>`:UO*\pKrMtL^<]gcI'$'[dOh5Pn&X9o?Q1Y>3t='6OO\>UTI(4-:6Q[,lW.-F0q#*0d8BNCY!l>;YaA,an79e"-@^sC>\NZPs'&bE^HuT"rg:`u&8*p$+qNfnbGh<ol,Q^8_W]u,QV`9(V7&"((,pl5u.7L8n-.1;);]Jb2p%h)Z*Fnr+$eehH.Um:V^i:VA$DhOS`dEbVlOO'UZF@rmeV7%^bGY[9C(@aXphq(_AV,ch.a1fT)LTWC,#S<[Pc@j5biQqX24ZfXD;+aE2SaZH2+YI+k4@_?[:TM'!*oHo1O&pWr_Q),REg3M2hl*;AR$2lJDFpm^7O-d$*(oDH-d1DPQTsq+lHNB`)g3l>hG[\n.p3CVjKc/]_0Um1A$csO+1E93"LK&sTk9FK=#clkq@U\Cl!;#$B<bUmr1=aO88X(h^=W%S^aak.PG#6km5sJ'b$Z3Z=3m7b*FkE/*>:`@qe9#/u@N(qX6O(=^+8#_"Sf6^\Qc,oIh7XIE(fT-_g7[VoYj3<ajS4UZppTgHjte[(/'s,dl5&]I^&)=m4#XJcn[We\Y7S1n`,epjbRY1uo1Rm&6cs@;b*S\P$nXel3U5"^pZ3]jG:U10e$Uk9\'.+Lja.t:'`@2@.:Da\=kd3RO.AkFZ3B]a%p8]i'HS)u?8r,0Uguc4[p6)'Jufrn)Nla<W56O:2VO!URc&F..)Fp$pb)ss<<nc'g-9Kc</[")Rkrj;SF0k>fpu+NR'DGP;4-&hf[Q0;+i^`;5J2FbQ^Yd/s+:Ih_,(b4Pu%P6ANND!n[^_'DM\GTFgC@#2#1MN!l<DP8[]3]R3VI;#LiCSOI$?UKq"o7=6X$-WGtd's^6JQPZ68`"CI(RoIaN&MMV]>sRK3JmH7Nb0T]1R%Y)2$/MV;0tb%[7dln[4nN8R)!Ebf0KLE6_GM<%PGNO@;\+/^qV2W<bP=mBc5RBMJ:F^jnR(NWdAVIEF)ZV'eA^++k.\<FD\D'7A`7u:E%;Q/7;n9&-6NF<%%9n"(J##V(CHuH@[0qHTd4&Wt-?i(a5+/Fl(B6W&Z%@KqC2'cV%ZR"=q3Z2=UC7$"VR!UhE_e@JLJuM+,%7VTd,AHZZt*8Q)H@/@1*T3o5ln%_N9#ch@qSh:\W]gTS@bB'Sbk]p;7WeB'Ac7e8=/nWU7g0GW16LfaIJlk%olN=@E@D."^`B3LI6N^CTegd[lo)r+tpdn8t2NU''u`JGrpkRT*tc*r76%`+3(;mT[L1G:TGt9UWB!;\dW+`(iAdXV?Ntj[U!a@]0%]T7+'0g/2cs4Z#c=$;HR@(mBLYI\/aMNLpGNeT-B/(#R37>I@@nTF+,AeGCH:SDRC.-B7Hs1o@W=k^H?Cl-en4QdUC.53Zk]%KP4K_OJSSqEX6hTqBaB3grq-6ToCo_uY+^^coPUuf#aaT0m3?BNj[."8%6[&hY&cR!4qJ4]8(UIF7g_%sVJ.MDltcL="#bcR0@*7E\Ec4WF%h)lHq#^S^aaXR1gE)`c/_Wp@?f08c,%/2>kubM2@Fg$_a=M?C,O7\+hu&"t>kl$:J%GXKS23X-X;An:O%a#XW+<&uKOX9Cmnj2ruf#I<d%#(SC02OHk$LWD(@T>D==Pe!^!5oYQii!eCtcC<#^NocE2KT1,LOV3aQ1Y/2kpX[63$&M(X*SgW8ruUC5ALbjNS)KsGNQnu&QTBtfNh+KHmmUln_6ejEuuAb7qr^f^nXCMeedO"VbiisB@mK*qoCKsQ6O,lO*ga3?%2j^bUPZX$-GYF"5([kk#A&N#R'mC1OEeo?0RLkq,#_nZ#r+t/<`[Xqn3>WnM3mW-EoF#\.C^==HgSIZ\&n=D$L#/daE;&m5nQQL_XSM&."/B\0:3l9AjEUJEUf2drq2ko2-rb>Jb.#2IDeU*SZeLi-]0FnRD=\M7K3LSE(l"kbWT,WuhlS1u&d[3+6"CiU,0:M<*"'H*a*cX''J1AD+ujb.hECWuR[2q#%NNn%q'&VVqZb#_1l3J80jquWeM?f[9*U'eP@t)T1nL",is9%8VroCTDD-*j8[\qf(_<$lCNU!mG_6$NDu_5XiM[8Ot.tf-u5O(e+g7[nm8Zpd%IZ0Lb%jkQ[!@15cMB(_nX*"45>qVMC[gu6t')PpT_.lLK$]K%OPbHBiJErK`c#ZJHJr/RRl]kj<liubcu'MoN0d3&g3<jrII4]QAMR-&pht<)&qoq/LIBj,/C+lUHJK.O#Y_rD)A_c*EohsLh`.Er(Hd\a"p[deOHFd-.u%=:F+KST,MZ!8.m!,WWCat$9_7aCg$<9VjYm[+#&N*Q(S`_2?DAg5n;KXgGUNe.hTSVR3.J(or1^ha>^d4r@3R.BZqj%'IsVhetGoSNKHUHou=^fV&iVWtt76$rL!N2VgfB@c"MsT"S_<BifC`AAR3CL(*671534f6tLs??=,4*fFG'$FZU<_=U[:SPU0(Ttem<*TnQRf(th,\q8"KY$`D"TC@u6Z."Ij#Z33Js@O-f*E&pR[Pl8+?7"qS>t+e!Z;U,A?7lg`aC].oh3e&1Df"7H.c@.1/oRP)?`Zpf!KlXEKpOm"k9iIm_Q6c-qK4a/cGue\5#8ap&"f)GufJt77MA,/)>%TZ[s>8T^qmOit?W[n%BUbU&BR0$Vl]HoF*H[r2lqTF?pXj!ac!lf8Q/OGidcr<]$u+F'=2T`^Ebsr"R1#lmPo``ht#NbbCkfN3LNDC0%7tKfRnDnK7$aqP<FAHO65n@C.@VXCr5+r[gMUWY'PKO7(4""@nPUa"*8[OLt`qqHa>:[S%2aDA/kdlo1;ci<4Qm:TEhTD?XKEf>1CQK[qbI6)skB]gfg*s0\4e``ZJn+_9S<YMYF&Sq`O=@I@>(l+H:W&0>;Nsg-;:@7t2W@4L#gjOq1Xsgj^(cK%R(p6>(XeD.,="EB##/^*R^D-\NCk$S98^,u^=[WikNP,/=^h&]h;>A^85n)QpL8*sLa_Pi7.iH)9lsIq7js,;/>i_,'J%p)H#M/J%M?OmNC+RqVc-'Fcgc7KDP"KG7uO-t0=tN,M-9/^9MNJTD[u4nhkfB3nd_aBUO3K\Bk]AFE7HscmVEhBlXTn;8<h`H'$$Y2^`74O0,TD2F+pK5#.-tbH:#sM<AB&k=J$m'#spZ?c=hPR+ToK/HrO-Q_#KVZtr_>ZWdb?k4K)U&_p2^G8OrRpLB7B,!6rrU!(';,-heDV9(5-X]fgQRi^^>2M*Itf$0`fH7gV$!B"PLH*9F-EQ%4,)TEi/mD)`)'TY$<cOc[B_ApZ`@u"&Lg9I(flr"a&Rf;V!Y!H[4sFb.;eonpafN[`eX#mFm"R0NQ\BG"rrgcPhp;^F`J4>'(H4+0=[.ii'[lFVRW2'qVP[RieFgDUpe_0Vm-_82W0p.K(biOddWLZ_O-H1[g\')TfIdOrH&;*(t4PhWbe#WlI/fMO%g9*B:9_lfG.NZPke##5TgIASk#Ni&g9VrA!Z5YbU!74s<<=D\cjlX&>qoT2?7JDdt+o"&Zb=pN,o_0r:ZoOcU_#r$W0t\aZr)29Z_7e1o:plqP(eH1`5Llc$\9Q7D!9\V7B_Dg0!^CP>]'qVG9htNf;hq([TKnn7j`AUY$'C(B6jCq=*LJ\?bSd`%/7]0W'LiB'sBAjSEFmGh=Bu13b3mJ-3fKZXZL'SAn>0$>QLu#&_<EXeQS%=<;WN(-FjoR?lVBm,/`,!d<b'HB8^*TQ9(@<,a\3gA*r%qjr!N3%hM8"QjhPMG6=b>0)__iqcNm2l,+k)2p^e8"l46h\H[&'[slo5@1RL2q#;^_iG5V"\[.WQ2.^P+,oE*FlHHE[_W!]-2.[$.pn-g/lH(EH%tIj?,qV-"21(e3!s3U3'9O%^ZIQ8tt[fNp5]-c`1ND*-\-,EXp;q;f6**09\nL[j;AcrYqgG.Cs;ijfWGg8X5LcCtffXfE<C`HVhr_m8<dPe]<0M'6(-$Z?T72gd!!5qSgk:#Q5ae/&a6]t!$3_XIss$f[d\3Y84ElfUJK6,QAl05GYr*B1_Q166j4VZ'O(Oo'Nga<X<llo1,f%rEI#ZGmSBc3k#f[B+g5l%cpZ/jCmFU1`qSJ&9jBZ]CAP3EYaj,MQ<d<L]5TGWM(3AIh)("P$d@0HM4A_1g!HL#r.n2Bl&5jg`*/P\NVI8>hI6N^/E9PN+E^AtYiYp%Ur=aGF;IgK0aWoa.*o'foD@Cb4KGmjURPG0NWt$"iKU@gacZlZ*Y%1[-WT@]6[Jq)#`oZ_'msO%n#DIpTF2L,KirS.OD%hi'LE_S_,kdfF9ac,)X#$hkX[;L:%A'D?gQ#.Pp\-lT;&%rmYIHfW\]=(fFul,kKaOfV8n9>"A<@f)jC;@IdnuFM@R4=;5E)Ea`:!(Yn'K^SRkh>[JX5?Uu!aIrS?cLJ%oDXbME>X%G=(P4;]79:.G(Xt!*J'csa@Io?'m&k@$ZPGO3D'desGc[RNo^;iG>JI^(&`Ko1@q[tU%u'i"LgV>[CY1;his"IDU`jmt\FD"ITakFP.ho:K]RNQ)Xlt3`56GE8jjOXMG"9b>p-C!#<%pK*>."YgI^=/$Fg"i$`tHV?0WsK@M@OP5:=kYt*CZKI-[_0GKG23H>KH=U"Fa[7*jhNrDNH+;+Yp"&c!HgDp6@HD*t4VMtKVa3Fbpq/tSF;XbQs(9*d[e#Q3qS\@.jdSU;\K#[:-1RS&ibPkUcb%m40"Mo2D<\<WY.k:pjQK;S@Frt;oq:=ZndfHY4W)n,\,*F.O`,''R]=(Wc2;pp!d=%lj4TpZ]I<G$S>1d$Keh@&snhEhX):",A9A8#J.KCqGGF[MrsuT+YjIM7"gp&u+NV**ZcK>+R[Qoj\GUh=h9]Be-dHSZ#4_6Dmk:tXV+5"R>`l1Qb\uneoKGCU,[pqUVu&>R<c+"E!I"Ak9$]3?^a\8-U[^hf<7?DjT);%EB#l3^/+a(l5jq%7@*lHct/mIn1lUGP$l)C*?ni;*Zt7[=)a"q.41^1jE.O1L\M6`L6Z?&aPKN:&pLt4kgeI5JXTr>tNfE&dk[0Q!,?hEuZ5*Br<N^braFlW`1>lf0"VG"s*XAWqsV_!Vme:G5>4n_488ZWbZ5KJk@t1J8Ik9JXH#j5_fSDjPj;6]Q$a[#m#u?Jb/"*tH>etfXrNIEkH"-fEA6M$/$!P@M(Eg.,8B4tKdWCj;%Dm%6HRq&8,d:,.SjgftH+]R]f-Z6A9$SbP@RB$IQnhoG*2XD=jIqSqO2$_Md-KXqZ0uX'1I!Aq0XgX'[LbU;i%V];#MIeP)*:+,GDBR:Wf%6lrnZ=Qc9hIf#J4[HU)r3Faoa00`7^COQ\BP=@-H6?CaCj7epb^,@%CS(=fV7?J-P-md1XQFB;UDKk%Ircfpr*62GE5Pl^[tYn//*j07TcGSmK`;a\kbIt]aF+=]KMfD``<$^Ef^(j>qu2S"@lM^.!&jWuYL*1-MO)kA"m]3!4.eX<*r[Y+#oqF)F^>'HtoB?7W-@TcYhC3g'<X"L5`=ce=K7$6pOYum+''u;5=@+.0'4.-.X`_H@5!lic-SijB*$Gtjo./2HSKRIdHTth$ib.]TZ'Q81\N867cQU(?rt@]-qDG>-@&t$g_o?>K][,\L-O\\/2laJ:oSrfnZk!Op7Q5k+E.[6$1KZ@Jp;]NaA:\85!Tf53+_lE5\44VF/*^D[`p!PW1e/P`$78eN7YV-MIHK('+%q5]@+X",XL@ImP1Iu9A46lcs,G3/:QfKVd!IX*qbdGmfZLC*CXmC=FFCI\MI:5oe/[iIWft-FFq`bl&<g!FZ&,j&]le._.WtKDEY5T[2o@G1Z31R'!fUML;!9.tkBfF9b"iQ8=HVgXHC6._<l:n4&6%;)'ZKP8=cde'-+Gn.5%6l5$jB>lj2iljMBK[VBne::inmhf5$sbQ/2?.3RH@jFk!d=&R="f<b>n-IK!"pf+-A-&-5lZ[;1lpW;eqV17SffEgCC5FkoERGlKb^DgMck[FZCferR8MKnOj)L5Hu#Lr3uKF#<l0$c8`h@s9RO!0L\j&EgQ`h*mUDAL()VY%;8=2TIfHBV_cCHf:%H2rR+I`/W+Ik*g_?PLWk8jP_h+X^Hu@R@o,N+IC7g,61j49kdRc2Ur\F(KOgKcpgKST0)Fn\fPpgg.?LDHaW>:6R$K=6LH#JoJE&2BK)1h4+XV_MB/r?-R!9Ulc_To[B]ccV%",s*^=cV?&;Uc+)'2!nPK:>>gHCa*q45CU4c1\J5$g8Mj54jH%gg'tZ^BIH,Bmo36LH$hGfl#.ZDS3kXN=DHTg\KL&H7o-:c3(A5VUQs@gGrQV*jDg8"%kU*kk[@k[R\3UZ4Q?HGr,+RcR>L]bG"p)=hsbR"J`d3&BWM!lHO+.(b;9umbYcHs9OH6Um%lcJ[b!TFaWN$-=J;0GJP;^<b-`Zdqo8fN(_#83iIZ<n_645(;3'<cu1+dYg1t<uqT'd!W,'/HEsarbY7-a99sP;_>*1tRN/,ipV"6.W._m9cTW_Mf238^MFWcll/0)Qu3(fQ-IcG[9B6j0W[G]j0cDp>pq<5co5N,]I9qD:/n1!ZT=Du2T'*5\=HmE@G@3Mgb(W$QOI&`[[P'RJ%%PZ("OPG.XBI+O&dN9+P_Agu>HL\&6lP%S#!ZrJmUU2PV6E?ad3XYA>tK8Z%f\Uj38eV2YPHlE&gX2VgX'F26'tl7,,P$5*M[p9-G'=5D(%r=:Q$2b)O+N%LkK?V&X0`-3[lVfndPY'+i3hmLu9ER1Dms%)Fd\;e+rNg,R\POk)('@6PoNr^5JVJhn#M&Cph7-F5YH=1^lki`NJ'^Ed4#$U^M]A*,SIBO&%F-4Q]kuZInCOI;+F'Xng?"<6HpCAAD14X5)'^K%#g`4(6.(6:'uWNd:AT"3RerS#!Fna)Eq1F:N<%(KnbL6\\%BB>sqSHqjAKSm[nCsZ)$jfbr]"ig2g>&J?2G#<rc3O_PVGLl/P@2oR_JtJrEls1k?qs<(%Ule@!+Y#ZgQbAGUNZTQ&2SgsH(su-suUl2N;T!f60sEE<;;5mp0R[MsPfdn_O\61%n^YClL1`0.HLgu*JAn32(V\<_I(*-IS;]Z8I-%UUbS%5I3JC^kkk\]%-e3VO[P?pQVZZj8^;7Uj^'0!@)32POh:qXLeVi?_js<BGqQlDTfQ-jiP?4s^d)jr.jKY<#+2F"!WrrJQOc+76T3[Imia&']VZ:$)pc%a"R0?K`[b]E&kOWE%8"@hu.,XgeZPbf=G5;P;m&QXS8X!.m3SUV&6]L8PmX^W8tM\YSfp(m+XP((U$m_Kr;TU-)VHaAip.rOTEG"e2N+bIPI?N[(>U[[9W8fgj(4M.H*j<@2=c'qdn=dHu1g+sQ4p=UsB<$cHDVul)*"d/S88uXAPCsbi+HZX7:F1Qd]#i[WR^ek/I3.,o""aK>ZbmmaCbYc3nQ?7>ea;]^$^r(jpa^nTd#8<(9H6qMc5RpW/d"o>,<jLR!eKf(o1cOIi3olUN.7;'2,/"CNW%rR2K9It5Ik5ifM0s.]hEKp3Kmma(qrXW5L)6pVs;EO8D+]fT4:e%#W'Z%e&j!F0+P'GaVW`"'/'bGP/^J-f7h#Nu[t-7@?MGp89"F5X_*U;_Ic))4CAq<FItqeILq0@RceeOrUkmRooG024[[JWO6IQ\&n^sqP)s_*:u+;UEGAdW^(D#=#to'*$=d,%m5;f)V6U9-0UK.j@SjYMENb_9I=e^j<p8_#oa665OHHrDSuthXX`]i^f4\[t)%FiDIY-\Dq2W^-_kMi-VLdd[HPG-cduM67NM+<$&CaZX/d"l4D9m&D8Sb8,\%:>`$CN#,3OUAHOQ@k0MJ!$,E[BM$a\6q?<R-pm9&/0DE5&BP`EiIog%ml4L@Xg&RLEmT'mlSDgB*j@8KX:ac?<XMgi//c>LId0R::/&.Ca7Qf6k_8)>@q!\$ibO:W)oK)X4;%%._i5T`4<O]uK:2P]MgI;k"hpK!Rp[>iOC.r#\;OkKsTN26M1!-)Su;7s@cWNNnB'cdLNE^[KtQ*f[2]b#l;7>0\5^m-Ak,IVE=6Pc&-grUTNOeNlYB:I6c7!H%8Cu%O5m7L=!U=Id<8-K3U.B("78G0ndt7PV/RjG2lbM8SKl]^MOsrF21P3f/HJpn"l9VcJ8)&Nn3JBeO@K%c^bH2mU7$pWQEo/!/'?EF1tXj=6D)(O.qOt3qL**]R8!-*d/bh=T`4o']c&$D?F(<'m-]b0Nq?';32ur`=s7!GD;#M^n*hljO8*)cp@[TcGUs^rQ$N!X`KfOqM?'=7MEd`m=RWG2EIip]g$UuM=d:$GCFFX%=GjliBVJN<:uYbL1ist._;4Ck^o>G"iDa<KRCX9YnNE046++lMQ3[upeP&:aZbOV-D.uf80MMD_F5haFD"@4DQ!U>7l%Nn8hVFSO(S0AKqaRN;4KB@gNcsLtZBQ%7:Y#(VR"dRb[]."!31t0;Jsp:i)47aPF?>i\lKa,T5ejW7lDj'JPgU<bX+MEkB?BQPZAm$p4UZZ$]oOA`hfVasO2d(`8e#0WkSKf>Gq+f<[=A"mn:>q^Zuibe.EG#(M7![7mGc"TrS^!?Db#=n!d>!R_r%4C;Z7OqL]mnCZfJ+it`qMKS^?WAR<JS.B%#MM-sOp;>OSJqe<AB_A5H6nX<Qd<DaOc7m)TK/+LH9dJ`$=o6+X"J(4jEf<#pNEU_tAJ,;\.IL*M#RAU!cb5D:6pV0^D<Gn'>[pmRc$Ef6rCJEBusa_60B]7_7??bR0Wn\JXoRrI*H?V&\hi?%9NMP8W=m'-PRfYp0[c@Ht*1(e2&S[j,JUB@NDA#VHc$Jft&uIO:1r>V;H!!(*rLCLpMk3M-O=mBtP>/.#ODi,fbP?^&"?:^Jnp%O[;r[&%C#fWq-o/KXKNeRT8EXq'lgRKS[p2g>@7/g[,,`p1M6*#2r-oSB0pt4D^X^O2heR"'WY2)oP&pN+BMGJ=7m*DIH24=Z"P,c8O&F0!eCEfpIS0Nk+E\(QET?uqhGY5FS/b9[kHgiW'lU6c*ktCG&GLu04pEYW(KGhdJj.DQX>pXu8Q//UBjKWl:0`;#4C?YM=EMX`8fc&CO(4=0T\s;k*<FV1](M33Me51V9#WK77L^@\4ATfKB0Lo!cR6TghHqaoc)MNMY2U.pfa85>Rl'2gWuT8/)XFcfKB!3.Q$WKf<)sL:a,r'h^0"Kc[2dZSSR>DsV23oO;N)N=S>oo-Pf0(t0*.`cn_d(6WD\'CgCa&68S=cHZ:>uEVroiDshk,POS9QCQ=R<2UsfBfTi>]1k-+X(-PHdgsV3O&-PDrr*6(;r^Jr"TerF!ouTdG.=ha$.Rh3\,oOE<$irl^A[k\rVaQB;6%3&**fh]B-.Igg6jr[,K]_Zc:!*2j0CJF&J89*%[oYmRRX&VI"LK;@RJf#.3jlI,g%&%+u,F"6PJguY-5VL9guamf!.c'V3@<f$1IidRA3$"h]g>S[XEU&#Ua#J7,'Y,P>L'*?lLLBtW\m?=41.s6M<[A<TT%Eh"68&Yoj'+Wj]Q^9'6Q@p6^>%kUaE2M1hdo]Qe6g'8=bYV]jEW04tT6>$hc;;n?E]dClq&n_iWb0mGYk?q7\;bWV/=ho["/8QKUucp2_U_DH"*;mE>.C[q<GjmBh3nKEGe;hA[(>E:\$d0e[L@>'HXq9'?mQGk.]U4cX;Y@o(:SnXT;)&Q`#7^IKJ=nh:)-ikI=(Zp&INk*Ar@o=X:Yr=[$d&SOs\1tut9a\m/uK\S5<-:cu*g4,Mauj:loe6)@)MA@<n1AJ*R"A;GBDm!t0mGP>id,,oeZUcslW)t=$[8=bIn`N/'r,r',VsX[k1Y$kPZiqd`LCQK]uiO[@\<4@[ns2YhmV"F=P;LFd#6FJsRD#in=iOc6DDuma!T%*%U#JU/>X!6!h$-H*pAk1-d?GQ;tb#TQ4V&stF\CYbt&np-$4:2'(3108S8C]*,l*/=@Z'u@9GaEEU!fV'On-U<OI&'p&03tpauYGHCokXBbT[aOc=CLK7R`!5tGK%Q-/.$jbn.EZZ(Xs*"7^,jg5k#[_*\5%d)Q'cj`qsk]-<HT3>/KV6*FnSrd40hC`3\T<<*"WL*eJ:R+nn(/S0=n#^'u.rFO,R0'kNu)&X:iV(O0q1Tb?cMXHBYMa7[@"IdOfm#MRi2\7#IM;\\l!eU2eQ34]Lki$*X=_g7R/faUkj%rUc=qHP>mrc3>;0P_O*j9Xi>bGbt%_;Ls!reD.)RrPcSG0-7J,P4hf_5_D8j]M-sN=goE<FCCO+#7_R3T-G$g6V!To!"*&GpMmI@3=Jt(#XKX4SuGXMXH[*g5ES'A6W^5(uXdnDbT&@ZW1-;:*('@$<gIVo6hVTm^;q"g_*6Wut^`QeC4%_+%)D#E+ubuqk%*"N1+,)lsI;,ZJQ"ZRd?!\F6a9%oF1?ho9P35qV5=&8-E5fl&@:#[9UZ\&*KR!,/)]tCmbH-mP9R):Y[YEotG2,U$+*&^MGU"aAs^"9_qKi[&5.T:>3F@[6M];?JB0)!bgj@Rp8DREX>>obr^hF=+@dSE/D:0h>,FrIQf3p-;g9k5/i,>)G'CT>76:6%adR&]1*=r?>\(C:U)J\NHlB*<cA@#NZAZk@tsaVob,=G[<q_!#GX<@eD2anZFT2he`8/eYsaV>Rgg?&[<36;+8fiV$gA$pm%FOJVm@JXj"KFl)h6c>0NJC#!Nc2A9p`OZd-:3n,RL/0;+ko*t<`';1E!X/_5*JP7L[\3%dhI#3mr8o<_f&b>-I62H8`KbAr3s.h;ErTu1oqV9n4S,Kg$!XA@hj=nRtd9t8HBURuV>LFS2M%ge>(8+M4etq<[:n.rDfjL,s:$m7tQZBR;Wg8k-A;l\`,M:>eKHJf(um9'[Q"S*_M'T83c*;2,)i%aWI30BRY4Y/FY7n"44+G+P&h!9R.D44"_gh9rTm(8QU-fm2hC[W:/Bkc2%G0[Z6gR=[I<H:8O:VH3CO;`7VVfLG3^n`DIk1$(URe(=La+m+/T7`+;Ii1ZL9RkIEBka92F&mDEp)<l;$7!2=,ZV'ohPVQWt=6kIbf/m1KLT=4FqkT>]I"GCtXIk4`]Z60jm*]o#1r^S>M29<Ie-OK!S$[6B1Y4XE@Qs@b)4Ljo:n.CGB/QM+30)U&kbCC:;qfL$U-@b,H"M.>''Rt/p4n3hk,L_u2$_Q0@ji;H8]T8'lBI%05LqT-t8hL8fq$BMAAPbo&W?"X5lQDe]!Sn.^@gX`^&BG:\ammrV\KDN=6>u<!dto3M+%\dGm`#3B@!i#D(+U@Ig-.I(!:2m)q*/^4cj[^P7cN%e=;$*`e2D=rc#[e1]ZnX'\Ln6rDcHirLjU_&DomPpOgOr[W@_kE4>a.CijVr+VM,,pY@];Tuj7Ck&T=TasX^@n4qjj\kM=d",!^V8AgEgC,@t/0ga)C."`f\Ja40s>gOfBB)OHK0%G/^4#sfHHR.4,_d/A`[c.1.di0oFSPMTFeUfYAW8sX,8mbCV<4#R0Z-Ok]2[<stT=+#Aj0?mBGe08(>6.eIMjqS#33Q\[h<jI&o@lH50b+TIA-HSJM66::KBIs,9(<"-'/Up-[WB:-Gn6O60s1;\.6]EBY^.**qbLneS4A=RV>sWST/![%)U%d!6B$O60'"o*?E4eePH!qP_"I,T%VgF4F3<>0f_)Df!SiG`&_=!BcIk!XV9_7R-i",-ZG;q;5"g[>cj0DthL<-:@bK#5--M/j:CBlM>.DsLO<^RKSJOh]@*,f@^?(D]c.d'M0Xgg26XB%=r)+->T.fM>#HTECF;7DlKY%hN*i+=.JEa$6:lf!*$7.5-\rN%Is!M)W@^_6=QHP*)o-I'tH]cHW)An6E6Pfo<M,oaST'b[Oj3127N$;?Fg/0"d^o@/)q7EQOl5SEU^U5s^fX+_$pL"cUho15B;jnDo(I9\\Xl@q:(=?]utku?+T&A1@1_GB*_\mlEuH1X[n#pa&Tt3L7q]+Z9[iNS*Z\T82op@9KFj#gbkLt62>MM<b:i%dEdYbVk9HHnEN7>De$uZU&iGaV3"fbQ+Sa-KZ<`5+b0G(@tQsofAi2@lF+K&R#>lrqP'>.%<<6h?B<Fs]0/Kj1BeJNMf$^F1j-UZC;h6#B8$B2QZScNrF-ckH$(BF=HT_-hOee58R#SI2I*Ce$,O\j@TKbnrga?#_>pN#`\0Rpp+3CVV2Z\mr^(/sH,,\=jb9AZ'<m;n/+p%aorCV`)q*Yd4%)_3_F7]%?)VDX`3MD'FFae9$][[NcRY=Z3^A"S(XMR-V,G*p,B8E\,DWSPhd^B2q+"q8-0,D&@$fUuX'HU2'V6c.!O.YciqEqh+]H?Na:QLeT\R?c>[>WkJ,`gn*#Pi+.CS^GBt!-u/=i17!HRlWR"@;K.s26Fp+MeB*h4JlO1i:p]C9aNpq^Z^AM7sskl"(f/])"QYX+3'b+`b:Db,WBLNCkar]c?g]N80DYqX&WN0'/K5nOb""Khc\2=s?J=PnA%Z7,ac6953\oXJ.U?HcQ??/\;akDWL$?h%pVUkcKjb:'K^5r),G#"=LW0jVnlMG1]3gCpHp<-ZFS]`Sn%3ZM@a,^/PI!e6(N<p(.#0>^gslhs1Y_c+)eXS\e@O@:?TsKU;X-)Gnd"83";M`];E]h$'LtFXY8)(\\ITE#2?p`Gn4jb>fs:Jno\HaXsm=hY0_el2bE>.6@'.Eg5_1@"hb!c37JOATX%Zi_`Zd@;8@/dibX?Z&DlE_@FIe#-2c55nB6!`_1GR/.<ar)9^Yd8uEDYgD7"a,PoH.BuWRhfkEhMEA!@q!pR:;6<HuH;X0alH)K.#8):DfVuhNRA7sJ<7m6>hV>6Jt1Ubp85\f7JTr#s%_4[_bEQ`#h2QS,-kc$o`[*V5`((P4PBeit[PC;0_t*W@alqK?nqmK:J>1bW=ddo/iZ-mJl:E;r=ZSF1Kulu5[\'ItaD2U:j'\+6r7iDPu5bLqAu\S;X@lDIWPm!;6]jipSOVR"KP<Sm3IC`-"KP?^Z&!0f&(]@+7gj]c8,^s-hRh2kb>G`_'\1.5uFW3)i[Y`r`'MXXe+5N:q)=%uH[Pn%Jmco?UBhA$5G49cBUpU#qMN#i&Zdc6$ATN4feuLEN2_@BU!_M;mL:J(Ktr+-4h)6Jc2U&:,"7M]#UO?pL88-?X&78$IO\'/4b#bEuG9B^tV1t[Y7h9]$o[A@\*V0(K@KWC`f`[aPqLP*?b-@L,)Njlk)_lrpkgViBHW``j"nfP*P]`'4>5,Xs6V)V=mbXgX)6`(Nr)r"Yn!9>:>R,>4>EW7,Pt,sGZCj#=Ve`Q\WM$sm1lfH=@/:!ggU,f7;)'s!nEBr=CaEiijD"KMIThUCM!99f5smhiO1t?7bf.'INthl'E;#IT2f,JAD_Z)$t5J]Z$Afm_\SokHjpa&.]0nT[]7m^9$Ii/HA1-:YIpq;RI<=6Y16TgqFcnWs=^kX!"GL@rWqdt5$6oi5MGJ4B$"olQ'"W_LM/cu_emL[2h]o(r@:$anLWNK%<1i2@@q9bOVW<\U<$a\cr'?hGC9?5+W<_i*1h9=AaL,=DsQpHOdi*!T>bOMGlth0mLaQhF&[i+Smnm._:523,!OVfh9!%o-igD5DK*>]EX<^0EDgFOcZ"^f3W7XNU+a,sa`U"g#]\Pj;Cd=Ih@hFe\=!lMZ/ZahW/,nXo7H]C6W$*mssKa:t&ToE;e8u6ONCJt>8'o_R+oNX"KfM[*<VDb\Z,,1DarO!OJ_/d)q:5@1Q\(+-haZu(t'WQ"1>TTJnO6g3D9AXm8`)m7N0n8npFq@Y&M2X+\lhrGt5?e8+c0@MMQNUt<Y1<gq-*G%I1AN`b_US]AP+I0R)UorOLn1F.RWo_g2>)\[GpN]jB4@^;&p:i.FU:E!F/i_[`L,7Gt7j\e;]7qGYIb'#n=5K^/fHC!a6`Gm-IrZ>407j]!&ojOM<`]<nQ(:OJbRo^NZRh86#VJc6R@U,HDLY3$C_rWr0'&Qp+:'_Hi&13$?f"kg,EH'22b7Ifep9GtEHj`9r4r+/rX/ST:@eDVs84[sMtToT2$]>4A^ui+Qt-SD+/TZGuSXk"t,YaoZXBc8!-]Ph.#&SXPo<tn%[CIS,7P#2&U*AFQ6&$`*KDhB@F$0/m$^LLe=m[@knOg^$E97"^'0uQS>PIfZcD;]a[-/PCN^'j#$]A92qQ45Hi/105NNuQ4SXUcIR<<KDT5&0oRE+NJF$u+[J*;AmX4;gHqi!0L4c5SPK;Qe&A&c9O=-CRo.TlooFYEPE;80o:5]J%9/bUoCEE(G/GukF'?FF$h'])-Qn_jiCqVEWT6X@.T@m#?lB^Bn$>j^Ohl^SpgGoU*9HE2*#;D4A-[_R;$^Z6HY2Y%O\`_%'C1:Ir-]PbJL]&CTBDV^X#11CJZ?`kN^=$)dO!H+j]?0K3)/.Ptl^ha^1('X9@Sl[fd^H@6"h7<EW`&/EQeQ>6^NuVEMR)tX.T0(A$DiebM%`aIGSKV%-9LaoT_G#L]j3p0/.&(t%q2)iRRk<tMCfNp:!F7RbdBcG4X!Vc;c3'-DO`DXf$dH%`q_VGA2f&UL/@Ekb[)01e\PR9aMc81#jLN8-)SpE)PUK&F&20PrpR`$J)jtJ_`MN^!I2h7ob*j1`\FVMi3%+1o,`pP7JDa>S#-F+L!E1."uE8bAfrRJQ]&Ct]?h0(EZR5Tmg&]KEP^,*.FilSW<ZLKJ?c\dG2$K[Dn_9ZQ-9V]#g:C0!(>*3!nM3\S-l`gnWD"`$2bIr)P8p/rC.+':"3Qd_BT^Kh:i.ChrN;/($oX*shW$i\Ph)"/n5pa!N#>YF!.aFsqnU,DZ&8\@1Z1ggA@Anf;<D+%g3@kp)U&lu7(!T;KS;IXsh8iE;#S*l>_QktGP+1m8$CI)agTU%0Ca:cV<dI?J,%@)_]E8m9u;(J^"\tPHN$TkHF;WS!*h!oPkS5HH/@183B8Q5]g]g<@C7m8:jS*E^es`Y'MAb7q:VgO]-gWMQK<C'lnBrZ;i/`G,s$PMPJ.7:SJl=2_/(@`GLcZQ/?_)`WEOLg8mU71Zo'PVa`*2+RY;DnFY[a7gVes[osZ(EeC!$l`*nn`Z.AA@:RUq!a>3U4*T^2'+'Stp?%fg,l[ULd[C(DVF5%bUiP,(>]]@,LVf&@H`BRC\QX7J?@#<YAT<SoUj^5;>="m#9C4lG0H,hNt_tjZ2d$+F)dYQ!1oer`lnkR<m5sD<gO5@X5lkW[okF7WjY9+IruQSqGug7FJl.lSdZrbYP"(Omg6PWojJ#rU;,LF7T/+Q1=UCD$E<&$u,')c`gj@:k@_6W$%/e=F8@8#f^I:-Y+nO^24L3.3ncX^D3]FM=;4pK2<.h`I,q>%=X%ND6B):hTAOfP>lMuR6W_s6mnnJAs0XSlcK+V_l=pS0I0/1:Jnj7ddUGJ]R-X4o]Mm:*1IdFmkZQ'b5808%6pr,E?26=N>"PYJcS9Zk6FfN]C6sq\t![-.%[Gb[J3[@3s93$F)@G2>Fq/L)a&`3kl.%%&k,UQN@tOt$Ifp"$#s8%ooRV`mG";@/@.-5W-.r!7C>s_Wn*Z'7iBLiXp>8S*]1-0idIp`8sI!g"lX>n+Ii+4IKcKs55lk$,?*e'-Bc:tS?7M^estP\_"1.?jAD>2EP[od>+f6n@)DTGtPF$T]A_Ls;';81@%pE^FgO\hG6e:pW[\qVHroR_WB%NDqK9/tEtN*G)((`"Kc=K!(Nd$!m[U38_<Vm7L150,W:O?Jl"7O546YjFGTu7U@-KCQaq6ao;sF_<0-?@7!#dTJ-Z#k)d3"a`!-GNmKj=R.fq9EbE1nV9N(Y6Vd1=Lb!Y3uR7>)1"V\q0jNM(j1#_SR`cNa&0<i$h_,O.#2luF8jrCNko/BEOODZ6`,gV3h#C*5!XaFA]q\u;r!J&q2r]c7<3*p^dI9NS_V'kV+m$gEqf*F$:!EUBP/-:Upmut9fc!OiRM:8b)q:^4WoEm"7#_;VYEsZXbtnibf/%Ga$%'NJ%/E8rpqQ@@UGL*A`kooV20%!hE(HSqIU$=\!n(+pXF@c1[ji^l<[ZLbF$2q\;GE;OJHgccT#,R<Z9af+cRs]*u[Pd=`2j,,r3@a$JW:QGq2"4?h7iKTjLmkB^ZV&L!VF63($&,?u4MK5<e+"RY]-I`#iee\3Q.oH8#CgY'qeLO^HJ!L"K3fLba.-KgjO_Qu'IFHKqI-ZNt,17*h0\m5C_&34,Dkqb/2:Id_468iu\;#$:eh23-+A=!:X9L;OnE#G,AWSXC1S0X=4WqD16Xqq9I<@@l8T5)\TnL1SE:8eaD3Rc-7fL]q,09Nl.%u'Y*"J_H:m5LC!DjRi.j[7#etJ]ZqC0PMoSS3[3Np"T9kuK;_".GBkh.\/U/pg3oKEYsK$CpUge1V>mtEnAfsk3d[NpqX(DXSa$cS\cEm2\ZJ3n4Wt[ZiAQk0uYhD#*&EiK@9X$Jh@X3E#\V'OL0a"pZ8IUu30^V&>g5rlm,7$NqddkCuX98%u[iE+6k/uu)#MG5>g,ake1en<&AE(<Jo4`Q$D@h$QH_H=d[@9HU,1@\EmD@D7!jD4FutFntA6n"S(I/E,53?pt]0`4FRkXcKf&EAR'q+jPuN=\lKO'@Z'#D;fma2:O,*#_E:*OB<CP!4('9^gd%p$GqeEJj-<5PCn.g3[Y7]J0VPZiU/%.7?6`V,j4VIP<c(@r0X7i95(o:#k1"M81>9noU:I((eIrb3&\Fl#22fiC?^f5p,A9S#DbE=aVUV;!?m^62:a5=-^p1[.EJ!XR:4W>N,jj!-<5f\Gr=hEd4\7ms@Q$<j!<8KTHgQ^ZmH?LMOEP.5gfCCX=$*TrCsn4,XN>4D)9EGjj0o;\SpHbMBr?7*Ja8%W]V^n8,ml=/-5dKT"S_@k`XEA,O6&1*L?kXe`cC&q=%$-]TI^j$O5'("E@^A3d*I'=7m`mo`1!N)R1o=EU]4mABB*$$jep=5NNqPi.c+7X#pn,11Ko1DKH6q8&AiG4Z71>WA-<2m[hSFbV7E&&[BW;-p.bq`_D+)/44RC6Ru5Iuf#rGa.8g0o<918OUu6Bga#\qWd5RS0%N+EL+o::4oY(^ClpF(^C&P.Wb/S=e#HNE%B$$'"_G@a0UCag.,Ls-=3)c"g1VhRB/^J+bM'2[WdJ7Q\1(7c=T3%Rhe/c#gim,JsXIQq87RJu]Y9;k$3dm&E03d:,2X0+B`=UU+eI'tqec;MCadmC=f'5G,BXa&k+bo69q*uE2uo@e2aaJ7?QE%1c&sT:h_%'A+atO\:n!c-A<!$:tZjn``?q&1$5As)?CK0=`_g>+n^IYQ2il+`U4jg((8ZgI*O_Iaf-cFcR\0h@AE&\pB!?fO'>UJ<q;.1Wre@m8c2>VGoCepNP0%lV,&]8BngqdG"M8]lL>(A]6jI4Mh^?&J%`D#MX3J%ECB5\CNR#?8VqH<&.[g5u<%>AkKt6BA_0%[dPVtX(a!j8CQOTlB,u4'oAY[dgif#M9BGgKjul(4\!Tt]1esDc0^bs9<Y-d+hL(NPMCB5e4&._%Uk<'(*9WoihD7Zqi44OlaKuYV,tA6&S;^\f@1#E4%egJ!0pGl*Zq7<6C4S\?7)R=m%X[90Dc#5\0!Den@<p/L_g,K/ag*=CFD8:<u24@B=nWi+FrSSq^L8r4m-S(!qoV50qL-?Y._;;U6H0<++!WJXc_V:P]:cOH5?QF]:8<L(3NN>MXfem\H@KWR^ufa0!.KkOb\VFfUkuiAJsoPjTtsV:XBbat]q<'?OWQ"&'\,T8i!Ms^3aNE^QJ;uW7]`@>'U>IVj6G+618n^@>N7HT=$84L7<f_uu[t;fM.#NTubj1i,qYjOIKs;\aVWOK<`Oc9lr)KAkUk.!bhE[+W'htH:IHpo&9:BN41pq"tbJjk]<;#t!__@.8BZ-(/V6N[11#_Xf%82/f0-@8<-GF'sjCg&7TS\@%lT)-fT,^je@Q4UgZtn_k513lA4]m5XF2qs"Z>S,sdEO3A4";Mt_D/gM=1dQ:8\CD<=Pp!\*i:8k>:H(reT,cTY8[FN?:E3#HU-Y@O;l:@45Dj[0"FX'bG8%LPI$"m/>kpoJ1G'7#_[sUqJ65\UMHEKSt]XHjG\P$cfKndk(N4!g/]IBU$LS-?jor0[4TV2U&@j_+cb"hQ[hfs.L3gRG).u=dc,R!D7YfCGlEX%YcI@0NDgn^n6$o[@+'0&83j5X#E";DPDrt\iuL=d1p,l3G9%F)?mIR0iV>1SfX=In<L'<(X@2LSCUi6RlF:uRaGa)M/HQnCJ@1Xg`7:?`4)Gnj!'4%KNkK+h"#m$a16:u0lQfuD$07mN`;8frXh@sJ_1"tDTkQHF[`/b0lm^5Cdi,18sGamO^8r@62/!r9S06+S,?Rp,SEb]2N]W?d'dWfC%'_+0&EGpB)g.,Cc;ZBV&ru1t,[@.m373(3m%-EqZ-3_q_A@Jrh9N31S6a2"8>aR$i`>Hdsq76=5@ro_pXO4cR;!'k'MD(KnO[Z.2r"jl+0gd#`aJPG0q$Q13fR0&+m$$J8#3pU?!uL)Z6&NeDpM$dZJtsu>tM"<i+7H-YSEg08C&P$ICmZ0`bD]'BDuj2#m<I,kAhs%?a'^`Lm\"rlmeD,.jVh2)"T8B"&$4:0*OYV/YMo5#g?[5NpO:[YLF]Rtn'\+rW/NPLjtp;2idE[S:,/'\ZS#]th:,f70,rn^tajhJK)Po:D;*ie4rh=(%%8jehIIu"RJR;\E$05Ee(9#n2.K$'EM3.(s?EWpk)m\=9CRUr4L.u+<;dVh&>S00!+=>.LnP"+u4f(*Wb[@8u,R2\l_`Xbdo([nrV$&3!L+G=0TY,utUG!Ke*9;7`ggVa"US(7R!\g*Rq\+rQP;LLLF]Q;l@kU+]Ah>b!Ra>'\+<1$=Z6^(6kGpY7Q$Vpq$?3dag`[.RpDh"mfDnL"qS'2L"\)^Aso;d<=o`rYL-]M!n-Z>Xc3e$2o4X^7l\%+hg:m4O'(TRc;jrq)SR_eF,]7]q$0;kP\0m]13\d?3#;]sZj`0`TEf.^@OOc*J\4A.i/46'jOnF3%,R&UQ7R,8,tmqL4-r];,J:%$"puR:3LEf:!U?U\>&$#,Pk,pHglDU[$adSGl(i'jp?Z+Ui.k"dZd7Vn;@$#W)a'!NO9VALTCO;*<lWX$ddsI$HQg8B('%ol,_ehjRQP+\CfK>t-pSJQ,NOVTf)WS%4q<hE<L'Eei4!G^&EM&k*:#A57aq-Q>-/5?F)Sa[d0SL")_8)5mCtGm*efA=[^&<ho+[c'l/-5FXI)-b&53c5!UQeE#C=ipOeISo0BmG)<%M1c2o>ID/K1n8KYVn'[KU$,W+G%H:=V0LrZdPU)!N2GYF@/LW\D>kP(-t1pXIL^FW*Vn]&L`]IR8>qgdTp:m:];'G8<&:9eT,dkVj36gDCjfR-t_cAqDc-`@gJ_=VDgfA3Y[C$!iPjF5dG/I=pa"KDfk5NSH*c(>JQZ%iH42Q`*%c6Vbr*aT-Z8=T0`U,'.JC9!=!U2?Fg3c^iQq/V1Oan**uf,:X0V1d]I.:O4NIEg:M"J-eb>P&*O_PXlb(7s.8]hA.c:D='Hp*3@GUD#h=C9q]$"HrLhp'NSl&huDZej12%C'A91>GsJ\7%WabN)1MCYF7;dWf<UAUo<A:OSmr1u,@4Z3@(:pHSnA."]D?-<(``C_RIalo+u!]'m1_O-:N75POGPCW11DPPK<^hu6rH+68?LpRN_(=p9>2TrHXPLFi<6_[LXuU\XIPKbDNJT9]A#QOhJ4I';c\1#OSN+DOj2gU2T#1!uVVW7ZQW<ZE/*2Wgd/r1ai4qg1D3jE[/nJ>m@)aLq;N>q*:2'.[1MN1A_&uM)dBM+$\-$`oD)PW0tt+\=#,a[hi56?^'+SK1+(7X$X#A!l?]X\\'I[r1O*lV%mq<Np^M6HJRH:8_B0)(jsPgC&2l`G*]Mu`0@+PoNXX>>`%`9&f)5''4A&iWE4qkKHT-``^'F-qr5L>K!4bPtH$@^+^:$1^"s@/#WmA*V2t4[-?,\`h$@*!djK.MP%ROSc>j<-^\/dB?b2Ya442d]fe-$OHg3lXE$uqce,:2*!SSfDUo;$lRI]1fNU^+2;/H64ag21PC#./92sF=,SOaKd,#QI'P(.lq&gA'9p?Bb/*RSED@`-\>Ij<ut#s@C0>#rQK<I;(%nC_;7A*AhOh(:*']BaD!pT6bNt_l&pRItlq]0?ZfLI>+C]Wm>BJim4DNa_:dCK7Hr[:+fk1j/q9)<e<)R;6E(Y`%uGb$tlbKo.1d8**4aOtgLAaFnX;EKm/(P6fUDLWZeW5V#`f<8I?Xu68474ZW`7oJ`Hu4`lE]g;NEi0&'dW!o?2!-P:\%,u'87?Ou&rDb>b!0)E6!.@`9+H\9Di2CdKZuoIZpb#;"lWFucpG`::hd91=`"`cgCQArdcRLUHfi!P"Q[`umUlu!9.**fEUdo$Y9r2F6DVaK8=,c+s$j<<ZoK5Z2_6cuG'+a3lR":_CIa,OT11!mQ15S]VEtV.u_=t6Gr6N,kO"q#?U$u*MX!u4$+i<:9`l4*_tp>J=$:Tc0I_0B&PZ3ZXc$9NCrsNFBM_j_.=i^sQR%n,1GBk9+&8tn[E)RD%hCFYP#8Xgua[Z==;m$/E:oF>Eb>VB)g=JU*ui0Q(g"I/"2ahR2W>pTPRE*,Lt(>k4@0bD<6DE@X%$TVYrotHEI_)&LNDS=!M(#1>$Y#upNPLZX'K[A34I?K4l33p3p*GI$6+qJ*/cDJ>C(.(*_%=ub#dAl)P:7XGEudF@KI5:6U.VgY>6>s[#to.cZ't;n4e^tGHVZHIPMVBRfOl?hd93VK&C.Ve3kN6O@;p3/=NCNX:'ig/=ej'O\S<$O-"N=T8c)]Y-r(;],bQP(&I):W:-n=nG4Ziqtf?8nHC"tF`jdZ5ln-.,OXe>RusM!O1Q#u8+Ya$_F#L-bug!P<\%!@dK<E07$>A*FU*Z5KC)r=qugBr;0jt=s<D%KK8qhf9;pZjE<*u7hoQuCq7HC_hQCr><]Me`Neg^Bk^!rtZ^1(3OkebT27`F*%Ei]<=h2t+Y,"MW<Z<>Li\d6aM6eG$-F3H$,>T1ZI7WtKH4B&1FF>b5$3Z5)A:)Gp85f"L*1Ye`,%;iZ:$FX];<e`bt\jP.0H?Gfh0<A;RRmbLYd9r<?]D1fNE>!7Oi$#5;Jh=@j7l\!bdN.^m"`96'mk![`PjmcW;2"H*=bl,H=..Z%(;o=qM:Y_R6<j7."#?OO[</BiJkh8PB%Xc5A/3-^b.P^.+sK"FE.$'J[<RYC`I:?[<)tY^Q;T2i[#_8-4/i`rrKXI\q[sh1RdX&;gn_6;ca=WNmW-;Y,j"*6]V&?8rKSA3BT!sZH-Qbc[n-Q_&P"MWDdWIYCc&(Y@bOp*<^[L-92=S=r'ZK<73-UTf$(=lne/!2Q@6ZTL-RI*oBWBCHKCd%M!E@.LO6.f,*m:m/'rB/Ue(8t$eYc[0SH6Xl/T$/3a2T7:3$.rs[%3eXQYeIIU'>Ku4m6ctot1SM?#XkD,\/u:j.!G41IXnjf1]92i.n5*1oNcl-L%qM"9,qaYg?Ro\,_AS$9PMp@GPG"S)b>C1mI[S#/pHF!M9LZs)-q0f;3t)oV/Bari*6+*cH[mT.))F7p3ff0p,?K<SS(7d<74Xqrj^E5XgprX,-e+RhJ;,j5'M<L:o8)sPpA4ZCfArTDK#nOGEHPl]FVa:BC:"uZ5n!5R\61mKY3c@([F%-#hpk$L'!doYq@/W8:,$Q6=*\jn[QO9<ofNV>.[5C7`St4_s<kKd,:mWaiKOEP@`kn=j5K2er$k,s_\5l0<!E.@:d<%fO*Irr%3\Q^]j\GnaH>[&cp_h$>4S8fN6MPhpToH]o,]]&b>E,6X8;BAj@8h/L//Y5EZH9L*q^R()krDsdNC=4a#QMU>\`fFqnS=1Ja78s6k`65;P9-E>2^mqbf=Bd:&+%H.dGrl((#'MX/`re\44_g>N(Y9uOI)<p7&\aG9brR7'36r.&l-HYQtcDl/S"1;D%Uoe:9chqHJ)>QohL%AHuuR'^(5jZ?'0VMG/05TqI?KqJXnfEP.[-urm6kZSgUp3N2]XC1FhB7_\)P@T&EfA+i`7/]e?4kMdd";LqTBnKt*]tF=25iM_:CEI/aSF=uMHf*#R#;f9uXN(RMI(S!HB%%ZZA1NhN@.^HNu!nE`S-`C/Zs:;)V^dGGI5X7:bVHDp'g=;`;Rt92)h$e+J\]im\->0gUE"uHLBs6ktd(_;&Shba`Ki$X8CD+MdPgDArpY"p9Q74l1]]HK*!*>#E+!pVKq:oJ",fO*lX.Z]f2<h^KWGFh.:5C<q,Ad`3fi76a-pKkLe1N0ftT^g\sfgEjJ1#=aLl^@J@17h:Q,-Vn9F=RugWfSjYHoPqQu\L4E749dN,j75`?8N%j/K&E41hE2E"jQRO%iokh("5U7?-#PaaX4mTG8;-:+>#-3,o=%2R1+Qd:Q7.F9pCr>YDF--j'QGutoo/PPicaJP_kbFuNTf&(X''lhK0nH),o:e89]1bhHA,AdcdCt&3FG?Ym&W1`1$ekHUMF$\(Ml+5A4*$ZfF$>S\=^)GRPY2Wc?^_fX9UGEn$/g\&I'n-.!l4a[I?U0jYf%"TgN6/2/0F#4]uqe!X_TkXj98`cnXdI&j\5'e^AT"G4XR9f511&DR>Q9#)$[bVX8XWgc7]f&ONe:8Usuk1N@H'="PkUZoq@a/d249Mf/G&@4#bMC:Q:N,<U1ZIOROh+Q(,[^H+D2Jf`.7uhb4Hu<tXYjojOGeHt&([2D>=K*%(r]WYNt%S0SjdYCj88mi'IlG=8[3_;b-cb,oG@GbhNpN@Ha[=8N%_P3\aLHN3=J6F<]5)C;$G\4BdP,`Bp%_UAsE(a$"Zphr>N*-6+t;W_NfgOdnmY9iSt8R6&L9?84>_oW*8Xq'q9,cJ[$D=+?aCu"`Skn+ZSL22sE1$B/##c[^+MVk?26Op,a1ea8E3/MO2/&Z0-;fM\ft^RGX82Vu4Pe+&>.^=_ttl[aG)@<>tBL+UX=_p'-.99(>ar>@S5D."r6oK.rV%NVtg->M$a\[q+[NB!Xcm^P$+E[-NonLV2tQKVL*L)Ka(`d]X\p5cS)R=@mVe1u2kmZUt19>"`Cf$6fFP)[LOdGA>RYHW2;@)uSq=iAt:nI9_&)PcEcG>.4$=uE$-ftCL&a8om3*tu9#ZiTEk.BF_S>>j'YZo)fW.>RE$BTC%C^[&_)*j)2<pa/hEZ=Gf%JRoEYW\7Gk"14$.1qkSn:H54pLuZr*qZdE7E7R-cs\0L0khKScM24mQ8G0>YULIS)o9)E<F__LZ$RLrSIDhZ!D[:fq00sZVVTZE,aEYfIq0(NHGPa+:!L%tX"I=m8RtI*>8?Qej2kd_Tjjif`%0cGkWel+1^;SXd-SQ$'Z=a_AT:%mHVicf5h;Z_upIbtNr+oA!e,dZf\@FmX$t`fW$4ViL1U&9aa'AEZ'rK2$%h4_5n+.mb.*emdqG09U#q]mF[*+-9gpEmaYD.LF"80G#-crZEar(X7T5-mO:aH+')`#E6uXuXQ*a*L5n]+>DdS_tpGf-+XWMjE1@Xo2?bNESqA.Ct3RI(toLPRE2A>im^1^$S$G*B$/$jtXAp5)-u@Z%r]5acSPjq#h)IU)S/)mnm%Wt:LbfJh9-Qq"XaG#I+HQT@>%s2rZ`4>4mQe<#+9BQB_mW/tS,ItI+Ke;\aOI-oZUVX]_]fIqNhC6@LCfd+mj[55-)NpO>VKe5mTgSRm6(5_>B6VO+a_k44oC_V9oI'frk9Z#Gf]eSSEuq*9D'fk&_HoU+%&o\f1Ld2>Jk64$/ZidEHLBsmHSplS!"D+SQ\OH2RgaY&prUiELZ>#LR@]A4ER$1LEN]<_'NI6%;KHSrF]DItoG(LG]P*pt1U[]_jI_"-*O9.>,62hrF*DR$q&Ae11M"q+R23`faJdH_Ts'AfJW`?ZRbM[_("L%9t?j]X9c#I/4r\<mP_D)+^rgBh35bn+RA!brHH@aX?8ap9QUP0fNB81m<%&^Z!W:3$c)++*d),Lt9]/2+,u;.h/C=B+6tg>t@4I8Ur:\]XslOj$4gq?Ee:rqSoZ@>9QjAG_tmuL9fo#fflEoMtBLTq&ihqLEo,>iL,,]PZ!h_Pm&@#6>>MHXLARJlfS,%(+4LF<fNe\'tH3>HX4`Z'9HUi+9R<AXGsW*_fh>0JSo-iehhimttmu$'SO`'=f^U4*LCB?9Xus@3r&!aC&EZ2'rF,&E9"n692:nC;+?7oP2[k<KZ]\_kS$Mm-ZGd$.EJE+F9*:Hr$RnP%m#b"/9T,/sh6&9Amt)isfG;hsGpU<Tf`O%SX$i^lN*]uW>dY\N9rVEJ_E/$=$6[.;L5/sna>pR9>A?b[E*ZrK>hm=8Q6\sOS_k9JXB)O0hF/il>.&m!Xtd=aGF_$WfU[0^XoX^=_Da6%S7$2J$\&b!SBVp[0hYr4hs!UV=bpNX55>2E=IPnsR$5SdNRbjM.[&pJ->E/O&t8d<_r'#=8S(`4lF3e-['=V(-b1T3jP=&0!o8AFiZH]B/Sd+YJd[BsI@H8GPhdh5Q^ma@.EC%Vn"_kf9P\)'n\85iE<uD4:JnH.#n7?jP%=M,_4NC_i@R<inr7Slu"r&9]+;,VSk=j=F98t96dX.sl";_i*+>_p`[u3V5%>+'GTslY%hF%%l!9J[@!'u0*N+pfX3k>6*mrRD.R9bgMVtec1Yc)\#I_@4%j5%Mb"p&G[`PqAN?`$9T*H+F@Wk(#J[/TR7Xt9s']Sc)3Ao7U`=G"M^9&<(X=S*&Z.eXE/fed/bl[H/%k]"aPN]'YAS&a[u;-V+3*$-]$\o+CrFT$^KakhQ^'oV_#(>81(sdo/8k&)FCbc$6d5H><]bBST7tkB2_gqKi<!["%Zp@`sQe-uAug6cK&4J'2F?e__!R*I]#$!76coao\NOiY*%nijuWeHcU2_1B>'%4Hl)nW%*:8YI+-\`+QJU3[*CjG&N^h!kkKh]L>%kF9eLo;NH83=^]5-DKBBnT]r.mo9(qS\PaBQpe`QSE.6-,=>p*<UO_UXKQI-puZ0&[nRf&OS8DJn2h=e8[44`Q?`!&E=ma_0Pg9DdXk(A26g,Q@Q6i2Hm2YRF4(R0go]8EdEM<_9-:;S*:TrHMpkf[0DY^N#l<TVI)5fB`Kg)FL\JCeL=8Lcjg/0PL]S1^UA@j7+cE<MtS)`bSj"QbmRXI$lWO4_!]uIi2ldSR><QLoGA)oW1,Fci;Tc\Xe(;qS4FZ)OBH^%no1b[FuPY2;'ti49jEI,+K68C7(oBm<YJ++;jc(D)'J1th9Fu10e0i0\l@/Wd"<\WMC\!/tJ4W0-.noiHVOXPeG.M8#YV_$c!@qL-jA8.4Ja;Pd2Ll4&^h0M`@ncQjPX.8,1_)rUV*0KH-]7<@Dce[DsMeSHC09N7ANkeq&a+$IGWGIc"&17"[Jad.XAS7B%lZ<aNMLNJpOGi#?rq$:YF.@c/BI?iqKoP,:),^d$lFo]5T=e"!%Q^])NLX4"XS%4+ZE`0!:CE:#[qoP?m3FCNqLW4V?UUN_<L4VTgI_@a&XtbC9FED,H[36Yi-!8I5Dso8'f=9WhuiZuf[n7hK_rna+3nT[NZtd<5Z4kS4^A]DBc9oum=$_I,#]IdkYX\n]sS#shB.jFN/%,t-MK;(%==%D]r->46@qQf[^Y(2=:h2N$Aph#qG3Db2lRT-]PY+*SkXM"]fhT.X2a>.F:c-&Q(dZ-&+\XrPK]c<g7nu8.bt91uZK]b4+0+%/i/L^#D?C9M]uVBUK(ijpfcJu&GnJpB5=aM$nJg,3ZNlnS\;:Nhie&1*_>'-Dr7h1dC3hFbL29=D1L+QG+U\Kul+;T/,8]^G==:,)@?Oq],ufn>c88jHMZM^YA:9\hFmn`fXn4m"B=.CJ_^=bO_=K%ooUn[MYsBL(I?1>!a/l:L?6jNhDlaX&blpG@&r%LJhR]BAgd,0fOK\s3qS;HaAs%Y/7<u>QR$IqF+_G!"m'B&fkMT0sBLB_k81A1]6M*$Yc%(/O#tf)HF)\"on=4V20Qa$bS0&;t3VtA-uuFJ"jRk-2TE[DoF@n9`?_eIA$mP$Q*6N!:S2/rEklL&WaR/gNan=e::3DMg&N.,A,LD[aAp%hl*7qt;OQAN_b3Cf0T:)>s*ouY^JC0>;SdJV9m6B@U6=N@0,nScTe6I>tDm7pCK'=c,F!@Y.0A"$_,m.1>Ugl?tXGDjD<s>FYL6)Q:.>PJuLm9Lh.uMbUC;K\==IjshQ+HnQ>O+g)E&.lrMrm3n%$J^u3$p`XU]hiS<ghpcoqXUMAMC+_M-GlIuhBYB&J[56fJ7FSINa\`7Z<?tg*fPbbYLbOeJ^q-@Sjj%<C!LQ@p3XH'OeS%X3Q&D_+b!`#?8#B#H6,N'6H#Tic4#I\>&>o]5ofAn+47E/XWIuL?3r#E8BIuScgiu-tqD%..,3N*>rX$t#^95%l8RoAsCr^!N:l6er\tD+-\pH"8NAck.]$BS]-f=0g8KVcXrSfr!ZUo'G0W9HGZtR:C'MUPjo`ONqZjfUO(1)H.2<;-?B;B*]#sAs]+^]GK.`2Y`*s$Je<oC/p%.29ip<03_C-"QFM#bH'2hZb%2%qO=,po:+qtX^U`Us>apqR>:OL5@c7G<]`;"lk5n?ePbj'&S=r8,5+b%[FFdmG7+>Qo\_Z";gO2"(`pm,3'[UtJ.i(%#?)*)_@DT%QM_^Nj-@*K!Or;.YOS:msJr+@*k\**2BZ,EjRO%`F%%]&f6[R_#hJFu-;bU`diBLLh/YDB2:"pkWJ=%4l[7S)"^ndYfBBG)]nj;(Qc%+9CgGd`uN$N7JXTfc'<k3T9_4^ou*ulQ/h\S&pssB@ATAGls@#N/r(&eM=Ba2KqHW1K3s]>iM]6."d<J@tdgO1S+[u_fL#%(+><QIhfr+KlXhl#!_1koi-6%%'.%TjVXf'Hmgo$b#X/P;;;&K@Q"[9i(o#!1B2V)(WVW^7F+=\-PmRNNNWObCr5^r[as+EjL^PtR:;2F^YQjF#OP>&0<Ki_Ee5CZUjUak_pEUufL9nQ=kFL/N\Q"HaVRA^DZIO*VRYkW<&N;7`sN11`=$QWcE_kUo#n,O3M7TQM:b.r`^U=t6>SLb#?$[=(.0@G[Yn6NjXtK'VPQm[W47PCV?pbO;6sLO^.n+B!GRD5R8g1*m-fX\_IlS'(^%!D`^_06,bkl3O;4E)S&;)I_02H;%^-(e!jLc`Q:9lThSe[\_AC]>9!-MPW@k+X6bTrM;Wr3'&]0iP^9?^#7cm<ba]>n\/g'LHJ(=WIpl,YQ[9)7l#=)Wi(Q%BmH*A)O@dgoqj(LBac#)8Pe&hshF]UWk1TRg1/2qkr(S(8Fjn=aD%"pAd@T;6=bP:N=>cq6?0-.WU`Yaa#(LlO*7A\?[Z;kXD6!n`@M2[RYE8qNJ"S#hSi0Wg1_rm1h%B\&jBZJoV\,J+d"W?*8A#XgF9]m0SNuCZ^jI0d`*>M]#f>,hg!mFkT2%EI./UW-\_]("!;Y-t[G^("rm_3L#^@efb0Jt_Q$qBqisHn.Y)[i*8A/iD>5aI/p3Nfo#;ZfU(Zu^i%4Bukd,@Y7KC]-$c%@l%gTPS%qi,+Ma`_1JXr*Y(mW<LKi`9cB,KulTFEJ?_KV0nKFhoZAia.IUXL6"6NcLTX[JfLL%'B!@ERr8e&UUPqKN#K:_CFW?CtnJslffVb^MYE%X71R3ciR-fPs^+M9BScKr)10PkU\k19UC4aKRs93jIZ8dVm$t*edY6+E*l]=4Z@82qrFb-*=0DMSPQ0_$#pVI?:=J=n^0Q]>Au[S!!l;'H)8LR3)l(,r$W7f6tR#WrE2s8pnYgi)/#D\'OIfPN@BXjBW"r+[%iI]k\iMomjMM4#Hf_nta6R$-he4=&7bg'Ar*)jHB4.uR_3c:L/g[l_5EpU8q4>rg>FO8`\_g4$^;b"\baoifV%;M/D'u6ZglO?ed)1aB5aFgsb++=<$su*q]*GGt`'I=3/'+$l6mX[Zs[A'_0CWlf5RJ&EdZc^D*8W#-:6]n'9(st9<$X/cHX!4dPha)(Ss=#)QaN"]fHXdWhH.Ss&1sP\PMN(bT@^+.mph8<$_4H\8n89k98omZF\PR7gm5@,3P'8n=`S-)G4rFe(/+67g1F[YQ"eX,g\8b\%a8S:IUl*T701j;(E+Q]URU`Te($"VVVE69lZ^$D`D9gUBRnXPk;HZlZ<8G.7_nYb-*fup]?46drp[cLlNm)urB/3+;2`cb<29"7#$FtrbarIETpoD,W1P$u4N(cO_trbfU`,&Ug!.9flH<m=$4sdjT1k7CAm-Mjmq*W;ETS:)L6*+$b6lD[;*3'VbO)l@Ns]fI]K&7Hi)^[>3Z^#E-4!j6%8YVoG)!;O9?.WGQ(%;-nBV]mJBf\8cN2dSb?)7r";YUo%nZ"p3*!h%4b6tCfQ>^\e7\/!ijmEcbo!6n%rb%,r^H:;#r7Q)$m$)hL??Ym*F?*f1_"W(p]N>R!JJ$L&P'VgNjEoi#iF!f.lp'(.ujW4SCCU@'g#RU$*IK$V_S;F.Cm"Jr*j]k!o6\;VPT9Q*+ue28U5c;HqPq4ncE12,oQM%=Z1pIU\;12_CJk`gXi&#$mm6[V#MRW'\-?`]b0!Lf@(%tBIY9jZ($GQUgnif%(%%%VLAXP$$ON4,s_W\,8L"7Bp"88%&/4HjB;`0Ta]]>:,"lZC4!8Qh"6VGD%s[eG,mIkL&4c@A(Bd3W$i3h6$$>4lF"!ZZP*BpE+`mt^Z$TC%V9&s/nA!$uNOQ0O82,@H&.chM)[X,I-ug:"_[MehBur+.<7WkPDNBj%k<uIA?.a[bLhE2!^@,?4Ul8Pd^bmb/,L8F%MS]cio8mlrV;^^)U5a92`I8Pk3/=&C6/"t[*%jM3Yi.1CVTYmJbfRs`C4mdF]XQ3Pb49*%4Y%,)-KSFrM*1Uksh^BHqb&V<OLK4O8.(uh+M+X<?L?3LKYpXQdnh7q:.@HWnjhHeL[u!Q<iB\i4La*P[K821OJpQDXrfa>+ja`/[M8CJZdBPiBEIFi>f!eEQ/H4J/8K.W1NbZ..n5M5k=U.kAgXh2W"EIeB=1'qJF":6j<i'X6Lr]>3>\/j1n.R-eS[+a[k1(U"2R.)?90b:rYO[X`:Tp>WrDW;O-_D81LEK2^0r$'R"T6hE(h>%^F%%%h=dL7pgT5EF'_`Z6Bb;mropebd.tV;)@!EuE28mfc,M2W+#Dq7`U?$VRMQ`=4#b-Ho!,q8P&b)&W$q$mAq&^2q@s.-(GFi$!;S+O%i^X&;$E0d](M7s$*,tO4R_IV_n3NE0Uhm;P\g8&>,Zq->M`F@"-(K\<ot7]OTuY!Z=C`*s"23u@BaYBpfuIG9k_@:UJtb-/gNR^:]iG6!7Q[s$>'Zn__U3[Q%j11[l+]h*Y=1<R.X#NDqKBqsM!u7sAY%n-P%d!?O#f:_g2n'X6.=%<`%%:sjV<eS#gUpb[E;gkD4t\pa)VO>-'G"rYi@n>1Ug^t>>UTg<nEmOJs>tZ+8D7?^sp\hFb-T]-(hq9m1+%O:h<2JK(cB0o%<q2f`e@@c-C%%l3FoXG'kh;*>RRGFJItFHH]POXWB&,5[+&IpRGcFd>j5F:I7gI(uNfJ`LuqJr$_Xq4hFosp,[j06DfUH`@'.GXr<CYm"k!%=S[FBX,U`(p,MH]Z'3;[7VA*VY[:cLl8LRRO`'tR$u^-Zu+E#/<>TBeSs,%4%%%Qk!VW=g:*5&9a+4Heg`acTI*2[XNID]QLVfpO^^QX+TMT=9i&gT3F<<-kD41<O<:dOKTIgjE4)/6Q^8#UN2`k@JUBhk!Zj<,XQ4S[Vu+/8,C(LD:&*Dbfe05/0:A-G8;>H5]4d_"k\I!08EtPJ/]`\n<Cq:>3i6!HXt>?FE3Nsj^"8M-!Ian\)_M;lC]so-UA\h,IQY'R-H[!!:]Vh<t(@W%m'i\]j[_%KG_RKiYG+/D22KI[.f!?kWs[hPt,Es:cc%"(A$/FDhg&d(6RALN(&C9fO.#HM@)BZRpASg%@q%nS^jX7)Z^m5AkL??uM[2s"$V4'].$eiKp2`s,!Zk9lMNbOE7HgVC3;Vc-a;Q^H=IiP&oqR!7>&k`%!F%%*4!\alXGh2a$+1/fP#`!LtOq9C-E!g8K4Q,*C1]:T/6!Jf:"A&2V\?JO5b-+`KY4RZN%$B[]JA!Pg$E4q8W"X`qKs$M^hJS7pklEH[XH3Vb<^Ei"<`qOJphVe?;-]\\!1hSJ#0ukYo+^K4?'I.@<gA#&Wut+qg[EDm$g5[1S^<%!7%,p4>GLj?Au]L1\$;,c"_/eoC.YQi^2k*SkBe>VQ%q9&tO$8KfkC_PsK&ZV8Dr@oU<^H@YHcT4=cKPV'G[%I%%%=>Vc-fZc/I]=W&n!WY*Am>(tbJ$Q&[^dClkLe3h^d&q[iCMKu/%n#;05td=<A''84f(`;"DW55=Zt&B>6pPA;[!lH$%V&9d,ZX+"VM1@iVSmI\@tWdl]2W#8FH*)W%<P%%lne_!7qtD7Fk<?H=H^n;=L'Yf-9Q*WK@EKEQ`q77rOtF8\iZL):'t1YI!kH&kGq8rEH0N!J^LXolIOs=c%bhgiE4>BjM)*>A)[oUr,%_9FS1"jR4cfkWqfo*2jY<1Ps,*\igKi]!uT?8BpEm4*/[]\lZgMW"#h[8M:@'Y42lZXM0;#c79461,nJ@rGI[K"+T`niO5S?^O])U."8#7oeue;UHM(F6P",#E&rE/>(iYEOpE2>r@H!/(c2PD50A3Vof_=S+/JGXkon9bhUTN.fiMi))Z+uT?kqU]_B7I6Df%TV3g3ViBFe$;R^>#a/M[kQdgH[KBf9I@)Bt0bgU"WsXf0q[)aOYuEHq,S=SNO/?/OulBKA)$Rb%e1Od?*?Gf7A^7h4#<eFj6VmV(#ja:O!irWS$-:V%##f+H"r`BCHkq-ln,`CPZ\jc,/m$[C&$7\7L-*:#Y)`:Sgp*">DXJU`+&P(CkAa5[7$[4k^+L,_=hu+D4pO>W3\s&4j.7<40tm<[YR/'4.]S6MO5:Nu!K\pVk=7cn1jd\9;/HiVd%I`%5[k+UC8QJa0VbL!B$HOZ?[VX)tfj<#E(IG;@E*ISI*r^)*NEWIoLMKR.-cf(U.l(0Z#Q4CgPr94EdH95@U$iA7nmles7+"m`Y&,!l>&tqt?g>bP9l4,MAI@s*Ac#c6.'E.4emP>cg/%.b-!N0>9la@9S+B2<i9Mhfi#g_?!UqdF*RX)T-at?-BBS\!4gDh!udkn;4&T]u<5>K=C#,Qpml5Thr$Fhaa"6FTNeFoG=!01@@N[B,Ik#5.UPl7VB[8D50gp@e3uNH$6BL?J!8rm:'slkB34AShtNJm'QT&pJI&o&@IfRqE5/!CG#)Kc#H1pnTb@MIQ/Nc\)>JfNo24DXEYG7fV`+D5(@Xm4asPuX>7.X)9)".88T9+930Ybd6eT81k(-+bFph#\4k/u=*Y01E.16j"><HeXUZZo/.!<&/'.2*8RehBKI!D<S33R-A=1_8+@<(+Fp+.&[FrAMK"=6Prb08<3N)MDuY([_CR0^1,P%7qjriG*eFM,V^Rpu3U>>&['e6R>8fVK)#\=b3VlQ8J_=Gg7KT=6']DP7EQ-!5GATHjCO$LFCJK&Xim]\_$&STQ58mR;P%;+.!IGEm/r'^dA(QCR)CYaL4RP#D3#4Z$:CeTtAkrB0M*OZh8;5"6]_\:*n,Fn,.@]+,NTY@$BT*Xu2X;b5b^D.sgi.HLe=/)9\[;+em>e]P'Kf]E[)D"Lp3gnjK_M8CJ_>r&r*J<s*0+`1(1Wc.f1-mbR<"jKLL+2;/ApC!H@K?+dN?"cq[iIY/iuO2P='2]=kTj8=rBd+$?-]kn\V0p"nslI^fC08,lA+=A@1%f!b1g<m+6FG1j>;X_(,m9X;Cc.:_&+[Ts[d=g_[Z][9?:3l@ZHHnkQ0_La_X,2b&l!1,Eu^6uWJs<(5L`MVn"]$LbL^Ua73Jgb]:L\BnPDU_8[@0%H/1ck3f0E;k58NW`lr<(<PmTgufA5A1kU-Bfs^hHus!$sk>kgnt=$Z*uU&[`ST*S#s@6Ifj`G:--Xto$"5i,#dSi+/hRiVBEd).'`M5jGJN@t6-r_-jSZVZ0H4oHV4#$7]qq9.k"g.%n33ggLa-WM!%D21=T]nphkVW!<Vu"S4GZq5L+'fW)rhZ@R+;olBKRG\qp(c.VPR`WRe!^maCbITq==g"()\^*FW[*7GP,ajU_-P2sGAMF[AE_'8@b!E&,-HXOrK('Yf8f).XWb-[QFA.AIYkjEn=:K"b@N5hH-ck"iE'G=6qd_HUF$+9VA[15(?2r888uTk>sLS4UQ),oWg+!?eX(e+PAU7=#h4@;eCcurfMfahpnd$\s=e.C'p<4VHS#.'L$PATh+gka:C2+#cZT*U.-+]VPQCIgVJ@;40T\RVi#\@D9us"k*($J1X*WG!c:qm"72nkAn(6p^_p%@<KMja5($GhW3&?V`bm5nH/CrldZ2o(uHJF+K<$ge=h>5)e"MBFfFj5X<2dSm^3FgK`Q)S9WE/\TpmQdbuiBjj:4DUB[Y*fQC(M>XP"S:6>7qnZ>>rfi(M%-8m\F*9nlL"E)r7CS)#`Ec6T,gsNFOtSPu/N#A*N%CWjS6+EA@#00VnAJafFbi-PQnIR7`c15=I3p>3.Ym\(_f]f(oBaqcOs<u(#:<75$trI6rnB1B1<e`6E>_3AX?kPtTV]"606N49sJpq$NHebabc4use5f:+IP/YW5`/ic/D964.+Kr[pO4TS\"-hpEOuEttKcMAfs$>>V6'UsN'_VdLtWUZEi%L%%%#Z+]iX)>RK=`%X[FU3\0]^S*-9[T\6S@F)g@d!r*cMXZ.Q#UL:,dG(Ka-9V%.GQ3g3hs+p`NsiA%h1Ppg^YhYj.l5TgHd:ZV-Y0;$F/\^gt.q2t-Hr9FWJtt)@taOm)ElL1;T+lFiKRCj[$5Oi?Vi*qd<hiIgd*(pF2JY:H^5dk?1Mg!/Hq0%U?k`S-RT?f(T/KO^Pn79N4."E7g1&^eN$ZsRqbka3BOmo+TSjL0E%X4`@#6KJQlb)p&'="I4<-E*r[*:ggO+`hW@42lT")PT?^@fZGQ^eE%BLLDaD#EqJ=LK0ElH&=`(0M8klC(,'#@:B;K4FBuA#HW%s%_Yb&qPE>G#244&WEdIll\t#P[OK[qZP=AJ*DQlk#^gpc]`Mt/.'d._^_p!V6TUnDrk@:&(6oB.118^Yc2];B^6<<20N]c]GI[!92$FO*64:Fd[K]`@<%8H%`Mf[=Zj;'#e./X?\',UiG'$WOsf*j2M*l3AL"ZF7fA$e)s%_u`cFVMo887X!)h*+RhlP]!T.'kiF#XddjiA3@9jPu]>8ie^;J#nCORA,M3)nnj$aIoonPZ*J[e6+Z'EhSWpl"hHiAhr%JNEB[qiJ!Uj"D=jaQ.m\tui'mSu6HGq2`Lk]Dco-DUphFIcWm4jL)dq^]fN:5]Ju!+@BRc8(k3pGMa_JWZf<M*V2"3@#X'&I,np7j)j9dAI'l1s%]P%nH3FI>SgM'8H'P%U>6o[ARY="!K`*OQU:H$CAN02j8/"&e5nN>]*&4CLmSfj?LdW5lE*=Dnn0Id4%]%%%L"\j;S<g7U1lc)jfGjis<6$,!-dPNk1)@qjjcnuk$ZIm2_O2q>K<$bu===\?Bktp9BZgMo2hC?%WHK>iLPt@NgR&TAA,CTTB(@,Aql#Q6j9?WG[-eD2:T>Nd`AIUEN!d[]u,`0oN7D*,+s';?%"j`H9l_5h_4@jXmfe5gDejUY;>.#C]d=fYNVp3`SS_`!fhqo\+\1T,a"CQ"NOLuI)IO+DBYn\;d7Gep"/CWHKWW\9Kof:)XeV,#D!#bKpMOl2EC#_9nnYP:S$-Mpli7`0Ja9SkN19Wg+=RS:GQDI#=bTB)`+FH[i*:=J%"=%`(6^EF*u,.Jml[Q3:EaAQgV!gdu8?.-oPRQi=eY4K>pN&9/fApmfg[-Gnf-kI[Wf0MN2^Cc!;7<0%_F%%huSBco/Q''I:8<fst(FrFV:9X\3fA9>'sKPH9"Nc!Y)t;^&Pr']p?Da6[^nM#K%k(9iZ4M:VNS)eY6YB3S'/hg`DH3]!2]f$_`[VFCF7AubUfDDa@>h8+![9s"]<(o.t*Y`Vm$rHf`;K2"jcRduot\%E%%%."ac<;jf2U3&b.ihP2ra+>3#Jgf$,0Eup7u>j(tJTWf\H3ZOKNqNU8hj?%g$,RW1PW=8D6R2V">qOCH8%L.%FPJCk2kafZ"'K^'TAU)W[KC]@mcZPH6h$\UeZs)j@KF".J9G0!TE*$b'b=)SYK=F^J'YH@fF!B?qJ;2\:;Nj=_I5@$Jc0MNV:d'e_3Inr,ZXU(?^;9*M5JB')gOUJN[iK).s/[,,C8oK9,U5rOes?r'eFRN%`A3@!:3<QlZNWkE98f*l5gAP.f+D5dt]b3FbD`+9*:A*Y=[Z@_PLAOH@0QfNQ<Q/S9:\&(nTXqGP:LYCH)j?dB2e2]DG7-Kb%?=UM+mnK0lM1s_I>V:Vhe%+E=l,a*%hWCdRZ6Sa=h.T4".,'N0-/\=8Hb<aFLnelg&p]NtAE@+<e*GFtk%>jXa$j9<OI^iH?]F_[>e_f;h$rj3_Hkt;2uS\Sari=4U)cO>ZO^BRJAj3RQ("fV<On"W5YEC[Uue&Z_*6=E5cX3Q1:n#hrE&=$>ajMHq?T+`W+c2#,g@@?bASbSUlf=1qI^=eEg&P[an231QNPE37qUT3Pf-CenJ_VJJ;m:FXY/.9u)Yp+-j'THh=1_ti1Zn$j!mTDEK1@b9Doc(E.n*VS`JXhP[jd)kT-+$^2dF]8]%@d)giI&P8Pq(4p(P2"r-4Z[PA1@%V^lYcNl9iZb>.b*B"!FAA5X'XFBta*(-TX>IN\E#Y:ej)lVh&iqA8g3ORcs!N,mMdmD%jL%`S'Z?'%rr"$^j-r^\\Ee:[\!V?[#C6)cn-O"`;h\'&:G`S1-@N/A-)I8d,]BkFabA&e6b_Y7A#,A(/J;J3QtNoP@uS7t1lV/LSu3r\=JF\nlc6rqB.N8]en$iGZbbFMG3(K.24[,%SuddP)PVU/ie=&^YKa!oTR[^0lq/2\;l;5G`&B%*=oG9+k7c3PjN4AJ<^Zk5TCB0LCfQE-9&ciL)Q'^@fu_I\=Ueh(^<\uD[7^fLh79/O,90&/t&ukKZ-/U[&P,ZAQjIC9:Ad[ar3#7ob.gf6@[r(u_s4'THK+]bk5u.*M>eG1uj1,U.J?rHRfq^O&:sQC9=)WVs34X8WA(G0D$l,2<3T%qOrnce8-$r5BqKGS'@jJZj$/_TP<E=9p:^Xp_BTBX4"`ScDT85F,t%82FEX*&CqkPIp:Eo7G:N1-!g>\^*o0&_@3#:"EcE!9hKUHX*bthdX[%Wt9miH_/a4UGgJ@h#oR*?>,DiVGG0V0l^HQ?TeR0=bV-/.@?usdMA#3n975d^HPDZ(j<R7YZAMnbUG3Wdo?klF=o(N_'Q/Bl2DnV>aFQWcOHZV[%;,%3=fi4f><C%UNi3NVIDtif_oK(;--JJ5uRqsK]u=:cJ%T5k/k?rN:huu^_O(kIE:mt3T+.g,IlOHk1qft-\,H7aT9K*X:8*jJ=11e[N;ZJoU&+mQ(%9!n@%]Na<T?oN%V,%:fQls@d75t]EM?ftp8oi&Z!W^]aPf!O5kIGp@g+;Ld(>Q[2L!%cJu*C/k_C9r0[11G_9G+'P?>sR%p1M!FYr,L]mhoq=0#!_TL<Z2(jUU8*scI9`[SdsRRPb7#_s]Um:8p>bLkmuTos^0V71K>M_8D/b+C6>hu3[!A_qU++amHnBup,k)SG!>BAg1A!@[VV&j=o3dI&9/\!K]T&U=Yj(2%bO@ec:KP]_GRlB^!3L=;>CI`[Ft%i^FuQ9VWk^P#-N00hbCn\P*M+^^g1++&$1!Fi.5%MLQMVDY"<oYr(31hP]jGd8t=`H3k-/0Hp[%M4%,Wfg1KtJR!4"1otA$JBSt&0AUVd[[R3+B"2UK^B/"L"jd39g4DdCTPsQ@1uW<A@s[)JCV0Wf=U$;E8WtAK0)ct:Ul8g[Y;dqNbU7b&!Th_l\FPp%lf)*:SLc2eT@m-spW'mg"<12Ab%"9)73`;7s5i=;ENQNPb!niaq;lEeorZ\,[[g3i0r;>7_b.'S,GMCbsU07dF58csjd"+KLE7RnIW2WMR/_jkJfIRPA=KYHA7U/:IFM2M%)jd,XJcu@@_JKcHDds7^m;>8]&OCGA[]+o'CQ@JsK^V>M!cH.aKeWW3Q?l7AlC-qGbg#%n`%%-0a)(T?\p4VKPS6=N*p.bY8)TT&%o/0gP5ei1_2,M(9'2.Inm@jK8ggT"Grck[4/'#u6cdVDdG0n3*:?2TkA;B>[r#T%^:<%#eA&4!d5W!;=XZ:V`!D0M11qX4jVd='C\5_Ii=.nCQNu->)0t;$&KM@@l+53XCY1>g,Ha[c=aD1sm8dE%<sV51i.PA!T@BI^ZnRoU6@6>;Rc?J@e>m@2UB:)u@FWn(_BRbb'`:\>!_sJ"CT<r-V'^k'BP.kVU+*JR]'f2<l$\Gjb$Uogr,g_2TsZBq3-W`F=H3q#PnOS,]e#n`^$k_M:.DR^Di$HKb:e7r>QV&+04o[)Nq-@LN&kk?NYa@G<kB_hbl?=hOW)"q0p#L\@;9*bG\[^DYD%dkJ2r;7@/LZi5r]5O%qOK?b2['?SYhBY!Oq^4[Q^jGX,,hK4UR5R3&3/?#X#rr3kj5U`HQE93Oqq:,r241W'[h#OtJh),Sf"(hq)1pC94=VX`ka#N+M8b3?)jljss!dK'ICQ2/(aBi<$<.f$car[1uAEG.+tDsfu$<p!E9Cu]+8Xap8BN)T#/X2THuMuY4jt"f1<oB,CTpHX*mZqufqoUtDg<-qA,-%>#FeQImhIW6_<3,mucWjmEAN]*Z:t=N*QGbscbf=9`@D-[$Uul&uh;2\/drt%^UTPGo\W'h3gCD[-q,OE)COAjs3s+Hj%k`iOa\IMEG(bhD$=Ru>_+*r4o=jJfg0-I<Q@-8\\k0-Epq:VZu3BEo^ENtob#FPVk"BK4_/'Je`4-[_ih-Feqn;053@OLK;27QN:Wa#Up=VuW>)nW/qang"&B;!FKuaF.IbK:29Ajc_pY8bU@f=Fk8^'Be%0P:0TCm)s;C/cnBO9V;K?bB\)\nF5EV(M/KU*;[WS[a59CjQUa8OF-rFn1"6H#R!G:J+O'\8NT/o9!%EYU+i]S24m%fR6N%0F%%,e\+t0PGgMjkZ@Q!/eLm,=gMd#LISM)=*nu1#^+`ho\d5U"k55$Ttp&7[<1K;#ac>QB$CL/Gi"U2*47F)ruhF.J8/!<4+)DTKBEa:)W*X]&MA@hTI=XkH@9V\G-b2UhJX69+\3@8NIqYS&)@pDgK[a5M"^2+,J]"qtr99AS1,C/1!stXto$aKneddB#DUrK\6UaQIUJ6,i$hA_MXU'c#1tH8HVV?n)!ql%NVp1HeQfd`#M$-cbL&QJA382%AA%@q[64;b0*V76c=)]rT^='O?_C&#A'%,/VkVdCN4>?[>$%OaAb(&0Z[^"P\!*<[s,WN@Y^!8oV\OB3?nn18%,8d:ej;o;;1lf55`fRIc)hLeE6'p'"K%&:5N!.HWa''LHlf3SF#9b\r<"2:S@i0rE$7=b._C+3Ysl$24k'YTeNQ2JLZf;'JEfhkNHLTNC3eV%\,Mg6$Fqf.(be(n#[J(d7ed-LUe`7:IkAq8)MmY,spr\lqA'NS9fT;;9+FR.0tq)3M*Kr-cj4pm"!-On-)n"J3b4ZT.bWV+r&E%q;)GnN\ge/=qI^aV1BpM;0^A7$Vis_cE7<K'!1O(]G%eJ+VJ_55O^)1.`PuB\fu]()sk>0rj'O`31J.B$'d"13t't1-C*o-@&Gt1rr3/hbK8q),._eC%N`%%>Or`>l$Zom>;F`sI5Q9i^ZN)E&g.t-#)<+Zc?/h9c"<'Wo4SkL;HaTRGW:eGT9h%?'$7I!4VpoAGW\T^MEP?qc^-%:/`>$t8;Y%E\oRub6(&CepcUVn>OOsV75JqBl!;"&h\^kenP"Y7pZgSEQSDt#*cC_lh(Ceob'0T4FCJ6+pISHPEdJ6p]%/">!3cE1NU_0E%\F%%eWj">9`J'ilc3MCKS0ejPbmfc;%mmuPl6^>$6t+@mBbjl3clt)%/V%MFhDX&7[jg$j#og\gHs^[Q01r2)FDO9..R\\j[W*)lBTP0%Y6p[<M%EcJa2Q[%cDQM!a%'`!$!emjb[CPpfl\[$l"-aV98I6o]oq6;AZ(9HP[W7FXH8E>j)qVtmq.Qlg.>!0/*8(%7\Af^_iSq$XA-7uk1V%bY0'/ipPiAL"r0W]@Q&6nMablt_a<bDr)TVg3uBuV2/InOW$%3I!.7B%6f%gCc2:TUrdTH%;_kL7j&?CHK`oYijCq;bP;\"k3$kl6pi\d[\4;gKmf>MZ=(*4rakiW)`>V>'8\)7K>'W,o?US\7Tn:tC%WEQ!YUo.")KclogN6-Li5A%g_c=,O;QnK].l:5!NN9XtH,BI</`Z?Gl7CQ%W6WKMW`S/qZ=;^-TY%j$`&"9L'C:($>[pA8U2"*G7OpPl!kObbc183*P_lgb!LGM8Y$t`3k(0&91h4^bUU)KZ$1FubF&SjE";k^%5`%%GI`/DR$7">#Pr/c+.1sY^+oC%CI<;SDDa2@9YTD`U8?";N!1_E/q@IjS1SMSW6pu<Am#<!T$p+)*H8Z[7'23OLp,*\_/B+#F,WGs&95?tZD1/Z&,0,ScB'8P(d6H]BhKDLNC5dAPNN4,nNruVZZM@eVCJJiSM"MZuA!\NnDuG]2M*G_e%V_%r58%LaRhp!@Q-9W%'e2kMEpcE7^(9]%XCud-)LOMfa+pSTnuK*LrP_es5-n#eNo&'m\RGpgfm[2Bs89oWk9(g)n*R'negc3C"Ht0L<mJ1%*s%MC9lr0L%8%4;q[-ZNDZq]!&^94eW7'8j2"o%6E:"_;R@CS'=E:CjdgH&PeD<+R(N*_(oDH6]/6GKF9\+"!R3'0OqFQZdF58c"aISYbnNQOR2=m;Wl!%,)GcJ9kQNk?PZFAC)X(rG6aLARE=2f:8Vp2?1W2`=&8QS='e%ng,A`;BbXbL%-8hk%#&"LT1>uk8IpQ$7kZTaD7;muH%U`%%14ilK;IeSa/St]@a:GhF@eNT7%#^DGV`<dD]OQZ8M*Oe`;q#K%K?/`ErjF+V`4[,VR`s3S/p;s=%\1'@p,="HnsF.?C3^6R7>+c8ctm5N5T"X5-Qr6Kd+b`upX\%=F!s;%')9RUP8Q*[:8:i,O]fmGJ[YajotWb6U%,&5%upNNEEVN;N)]Is8(M"g\oEASHKLMW!n:t1%`P,-NT#>"c[lLMHN"3<FX[gH225XJu*F6"F7I!k%jXS?ieU9%>9UV`5mjpFi2oBYri6nJZ9RJjSlTV8#-U\FkQ4p>cqu/Tq4PR+2W8d)^4Sk]WnD+s]as_!(n6Y91H_#>R:RYX6-C/X3p\FB\(]L9@s8DXH*q19!Q_Fr0\RUp%mMe%eZ"?D`L0NdDfeu\sYruCS0!Y5[hMH^lf%`q*%P?]Ms1c+t^@DCcfmb4E)<hj>n%-se=3d)S)B+tup14`+D_Tce,,ShKZZYICj'W\1Bf6^$c%528ChD+c<&LT;Zs3YD9$dR*#m*Z83nFC<>#T)Nb$1(tem?L"T9,p(5gl0[CsGN@lWH"'0ACM`?d>Cr]sdd4]sf0S$I;j(4&m%DhQdT3e;m?l$p16`T(r0R9A1jle&Eg%Yo5>l!ndn%NpQl.g4NW<C;b=_^"5?O5=QgdFg'D0_##hTAQ@Q^)CdGF$f\6fepH&=j]>,LV2.t:EM:W0tZkRU'+6\$)B1EnGAG7mS[<^pp^b.+!2<(0M4e#X7AR>:VS5<%BT.+S)4;C\a\JC"Rd_\+EE,jOI<\IhZB5m/C:cVX`7tr@oh)dVP1"b*eUUWBl`ie#LCQp%Nudd9Cl-_\p^H+tXncI_?]+B;B]4ha.4)_O_Z\)4%$<`Fe66:4i&<Gn7i^B-iNU_Q"J2&-@t;3_h7&op3fk\75`?!JI_dn!n&2_9mjU_%MXjb+N8XNdYqje659pn)mA[gZ]P5O]njRF:5qdE'LI>6;W]/ScRt/(P;i=QqH/4NU-'9.&gN@iF@W`3gYLrI]"FY;bJ=)8MJ/g3_*9X.aaG4D$TN/1ClE^hN&-a9iYLX)a6(8(m\dEfmcEfFV5Jjsik"XCVnV/mXNVH6Z:;$Dd8`lj+eIYI)U,bW^l5fp1Aga=8ee#RQ7oMn*0AWPq)6kLGJ);LK.)e*$N.A_KCiK%7VKU#'3o"(kao\m^C]065GAAnBok`Qq0T(!7%#Vs!,#%bg^GC$51j3\lc56?.)5V@c$EZje*SHN\PP:d.%(k.)[\_Nql(_K4!(7?ZhRT*i-0#\0T^*4o4NI<'Vm<,[B/<eA!48jP&60E2W):u!<6C."Nl<>L\Mt)n@d*)1WC,M]=lgc5,4MLV=!ZR#p+'hs0NuSc6H"ONK1;p+lYrM<YBhc"j:FlMZAX+h`:FAERehM%c83BC^/R4j4X^p_YV`[UlR7b:DpdA<LZCsrF01B!ec*UV2uf"HJ@=<]>283%G5%nT,ChE=Z"J]-#fMO8PHkMQ(A_Ip`pcB'uJY4bkus+!3Dk3Ba,)IB?A?6Chtmg%u%%%OQ/!^'CtS]LZEloXsrOb%8m:Db*X+Ci6FgS5WW=A%D0@WbtUl!luG&CO]Y,K/E6@ebQ"00.6X2k7:'K8jZ7Z44$-!Q]Pb]7W\_hBk.*J)U3et0&r*j63b/W3Kc^l0BNloq]"`[<]$8b*t*+^-g2sD3%55%Ti_1&q1(Z<Q-jL'bb`:O\W[OPO@+Pn/M]as$aBE84ShP@4NN0sL\Ati=h*s=D1LQ+&hV`d0a4LFbG04"VG[n81UWb3M%iS%g7tK@#>QpsL[D:<>mmC^n@"SQ&MCC)EAn6&7UBQPK^=N=SBZ)]2utFTRR],Ju%Zt/p"H$aJM?JSkgJnA?Csao5_q3?[+P,GV&c2gLkT6&elSW[T%E"i8-=6UGQ,i$t*KGji+0la*,JrBBh]g9[9Y=t<jP_nZlie'$:TZEqTNQ*;24km4aHGLY%Y4%%5V8]M$NMYQ%U(jX7_55s@7HYSoBK5@CdXZMWC.u=D[^VYMt^g42bsmDDnrAh/.:IjGBLufeFcZUn'*efo:m`\!S+Qc3!aTln&0$LiYB7B^\710)8R:8J^1Y[ht<@cKogMRd>RnoGI:B!^&1U&L'NY&K`]i(\L<\^(t/[.>4V<'1nGuqc>o)"1@,h[Qk^3,.n)Hs3d-`ngc`#Y*3E$68OoSH(E!VrOjm3Zu7G((0Hc']ap4fBe\jK>LM'!Hr>ZL6k9ZG@d.U@KX+*h>1joa@bV%8l[(_1)9e'5oj8VFm\Lt_n#Uj2SpT&2^</oM@("*B8*T@DF`q3G72CJs.>,FD@^h,$Ab4U.OjibrYhRE4Z('uW%q8XE^8^Aj$`AjPM/G\?N1!)N>;KXbI'$C:_%:F%:SN+R!%U<k\*&Up1t>P85(N2-!#8@VVmDo,oGS6)&XNKQ_jp_aHqI>;fL_ErH%t=%%MqY9#Q/PIn'iOu`TqLJ@25@Mce:U\eUcHt06tXmjoH<!F=3Gk4=['J8)Pp,h%j`%%E)WMZD3k?7>mR%q8.b,@o3b=\Cu\5tM>P<9md3*2q,Vn?jJ5E%Nca7(BIEU/FD]&fhiGUT_d8/&B:s`9\D2d;0+';;nSA0T@BP2W9:5;4R8-((^S@^j3-FgT<K"hP^aPhRBPouFAl"Y\S7XH`V6i#;f]n5Y1EqnG2&N7n\Gb`kK:PB\CketIbY3^Zb^8KCpc52Ah&=SXhLeiK^cMdHpNjbbc[oZ]j#pOjlpC!s)^2+QSN(Udfig0(n8\c4/;^9VX@^G)R#>NG4>#i6)H6,./q(&6^FQVn.b`#k[pIJ\eM3bDZ=*^uZSuOiCe8`405+^GcC1[Ei7.M("rs0&7s`86hL[ZC!Z4Im%hpSOE@Brj.d7O`a&8Dj3TPa"nc*<[F*,WBN</Aehf2mTZq9Rf,O6H+t@+_InFl+]%)%%%6>d6\1[JRYAK6C!$>[I3W4F']p$*bp,ZLKg`?$oKPe+KlV+kY$`92""Od0T/BaD*F!7W+M.0^*s=UiST$CS7Sbma^nB$9F-\o*@gTSQn]5l'3WHO)1<k'2^*pj+KX<4Ue,(=0hFOnYl^$tJ?Mu^TF/V;ch?O)UR^J&Pr.F:NED%eY%%Kp.W107<rTe<S%4<e9#tt'@K:Zd/k!.Hb<X=kFdX[tc2NVk#W7V1Q<IqrR'>)3NqgD[)fRcDsS)'"K)Xq8J]iSIU]'9G&(UCE?nkSA_QK':[!=GJ7n_HEraN:31q+<b.#@FF[%q0K[OulTR;iZemXt;am+76E=2aAXDCkH^qJ1JB@ml>l((sS2irF.4>sV+<="5m;;mZuWj<Dd'QH4h\snHWBBjgBj^_GtgBGa:;TBsLg'4cj33QIB'V_aEXIET&fdc_8#XFN[a<kt9qo:'t=L_snMBE\e-`"*\];O;J+!scH3Z?aAGfULkke+E3bS=:t-YLJh5_Z0j?4Z16!MYO\2^:LB<V\hV^#]inV))FqO`ICjQAF6PU8mfbh$6'^*[6^N"HHU(Uf6CoIG]cJIHV?5%5h``J2h1;*)];!fs4`7h13#QYQel%9B5*HU?'.+B-b*lL9miMG-]urZf>"J6_Sn]Qgt5Q,%;)NXlane;a#b_Xo7/162_p7qS+itU(390X42,ZT1KJZ<10A%CJ%gT,$H9.*Bk\\']O+nt3VAF*F"SRT1q5+(?"bV4T)T3q>pM12f'ImjU_#38rN'Tlb0a"^tU1iuF\+'<lF3nZuHY]M?p'3KM_G6tRG5P/"136$k.),(ML*">Z_[qKr+ssS(bS+TeEkhO<#_'Z[;jLb95nOk4$Z<&^n<%Tt`]7C)Lgi4WU9T9\k!<ng)'iNnD4GSeZj_]F;NG":+E:DT$W:S;:ZJN(%Y49W)7/%I.dbP-!_@sY:&&_DuD%I`%%(eER3-:sslB_sD^XPD.6r^WF]NApjK-ZJ,-+<?Lb[t)H/RQsF?Bm[LLjoulK@H)Y+tBF\WloFt(n59F1boFW&aOQi7`\?Pk,6m$iSiN7`%P`%%*uA`a,6+=aI2fY.'S?/;*!VZO229GoU$sQU)k>[p<d5.'^l?B'%p![&.hX?B2d]G.'*RZI4NJg4oNSV44488M%I`%%Up[-&368&Bt_s4'-,RYf!3'X=c))`L.YUcT7FE6#`<-mOC)&1D&Q]5&,1&J3V]Y%<bC%@N/Bn=8C1<MD_q]Pk/8`Oq;1$JaPY""rac"[[jUVk<h[\N6u;&gk+9XFB09r57>W^\Ro0JI][C!pKAL$#<]94:)-MK0.\tYNEo\^1cbBJq(Xg`_g%uF%nM(r_>a!!dJ&arr[9<=dkaEIbA4E]9_$;rlcT-[M]@0E^H8FU!iU/Y'q+^SjjD'AKV\i4WcVN1QN1@WbW0O/--+E=EnE<XPPr3h?a:8Hp/RT]iD^RDZRI$pI,=X1j@I@p2\-0$ql+0e?Tj*,4(X;G*O3K<KCj9cB?9[?*Q*gqCb@!K\[`'la1hQe&RC/j-u-S6'/<#LBj+RZe[6[W6XAD[.:)a3g:Z)3J3\JXRa#L?arXu;blfh/\<_G#Ak%e%%%9;Y#NBI"48i3l-D92$i[AM^1B=5I3`:k>^ogNSiY4j>n&4\<dL&;\LBL+>Q\:1@ZV&u>)3,gC2@M:eGBTqVu8UYdO6=8UugTRl&Lh?p(aR+c>)6e_YDaO`a'LaBbuPG8B,VlBjj,'?mo+E\@<W_Y_)N50ET%`739]TF]=h;RR0>GWi9huh9F'CV>+(##WOm&SSesj)%Gp!c$JNsDDt!>lQuFplCQiNrUeB^*"(]/hh`3G@SYL@XSc]0`"gBEe4]![+>ptR"JIZ4IM":g\YE>E@rRAGsM*JdV+0%mi%M`^ad,ocLkeW@kDoZSoeFWMSKrDZJCAup]4.3PeF[&j2U/7tCRBj1'^.aB-#8!]pU?%8QdF@-KKoeRfJb8sYF=`X*H<Z-S.T/CU=+4)HG'=-khA+;O"Ic^t&bt]3]^0T(554_<'ZF8HS:VQ%5U'c0kN-\GBUpg+iFU;jTS!1A:9BL-DbBJnudB;BSIluu\X#.[qg*#2%->P`09Bi?rnJBg*pG"L'sJFUJOT9\X)aM@EN(Qa\``;W)eR&#Ihg*(10-#K'MmF2DjqQSh)^n[+KUIRG3HlXm;mTQ$s9;2['g"4#=L$u71'=[)+Qka!_EEl8#e4F4lm8QmOp^.G;-M-Ht1U'XY%#U9T`?79r%[cou2<Y0MSS`sf2=0_FKSi_P3Ou+Dp<[t/HBu',^NVG!UL3s`1&GN1c(k6;@g7$Il10:`L"<;<8I5<ubA%8rd6W1$Kkl70J?.QPAK"7B'/(&nl<=Vo[/fr[:D1uT9NWR[:Q:uTrPudq$b%.?<?4\V,=[S3plp-$Q.-SCB,1PH-0MRWo;ua>>^=XR&^+@bGmRhu0JW?lr0*>))P_#TC#`K@4S)m2hRUZ.cEJAZ(%l_jRqAm,O[7\g=XoF(;(Q*)%:`%%nhIi#a0[[B8/^[QrB&]Qr:h(%#Wj@=)^Zknj??U5KtF&H>_/6SnNdTt"69VR((B_nJo]r;cG6^>TEl2=Kr1uM;3^m]48Na5UE/1-#Ttu`&l8836NbU"gDO<2VBfcA.br"sL;*)oL==tm7JK+7fc9$d%.[L'jc;NBu*?jriY,q5l!V_Oukc1dk'LK)f3SjPl@GC>lqm1,C)FrR';D;:'9Qu?4\Yu-upA!#5i.,Nh#2eC),B/*G2Mo1DXp.%QrkAKIi;B(ih4pcGZk7uC5hFo%b%%%1g@9;>So#4!O<.S0\5LClOf$Y'fAu@4<&AB$4G+<N.?`8l"k+Q`3VU-QelF>Cqp5kcJIammi]kN3<.9V31*s8bKDOS%;p%nCMZoi,@O3MWGl^:U5\.h#2.iZ_W/!q6c7t9TO>Z8RgZ;N63I_a(*2FbJ0$[1LWL>^^66GYF+8a:KU_[IC"ac?W(UiM-7*q(1mAMpK3A0B6"9i,_h.+b!!U:6\rBM-6\F&/^_1EcIt'FcJ<H?AV/\dl_o+OkW9Z\F'LC-3=Uc1=7rAD_UBX"4;^pNo43k+F[8A5_QaKgY1^+G!4Q'^/3Is?(1Y!lS=M,`BtgS;]]dQd,7&<4e!^.ZR2rUp'O2)T,_(XU3.k)dPCpk[?ADD_>P\d`t2-T;O+nIo!6/Wd#F`5Q9nMl(M<`U<*eg^tX0gR[Rt,/eAR3="c$YNm3Ks(2=tD8.ZWJ\N<&"JdQiP5W%@19J^,A5GLt'bkkoqjZ+Jt"BA%P`$!H;jc`iA7%*jaa<)j?AZ:lD3N?85g?&EL&\>iERKcAS.V/%JVa&,"AB(>hqcR$T`5$;`i12\86n`Bm4`,'$]e_]N3qP:8dp2dKSmu*Dn(B4G&%'>b'i^T8!3mOfTt3RO!!#qmGnW<T9E[X0k[>kjNW6K4pRM9,-^BO_e+B!7J;pF*l'@o7Bh*dCcQrh/;Z>2<,;9_@$r^O*>CED&_s'*K\no*%X[@=FY<*dW\lDJa5<hQNNR*eJ4^He=9aAm^"_kl9)PVpdm+Mtk@&=:.Z!?'ha&6bLYq7Db#c5+EWJ"@#%kS:6a?kD+Z4QdeL#Rn@:*"*))@e6r/40m3dIpL=m,F`4Mm;K+!7;+!l0Ep#PGTO!M-@4H[8lUYmpf1cundJ\j4KO5>F>mD6%.dqnYV5+B4<$"-6a24L-Mk&2'1^9od95:[!(/.n5p=;[!(>-tSP<$`Q("&MAWbT)lfl.ib71+^q;kDCP1Q!oh7f'&ncZ?u&j3g'+.oTtq,OcO+$jU1pbe+gc2#rl.iUo50/MES%]1>[:;onm/?CtlRqoT44'C7);/++aG(g9KpT[4d/>N?i,C=%bIs)AXCbTX1E"UXWDPC9^6kr2#bc^fk8>LfnTV^?ZRAK`\JRlJCRHgkO3$J*E'1!tt@sH%=PqX=IjtqZT>PM&ZJ+oKTcA-@F+8Z"a:,fLb:rLrdf(c[u,fpco@,aF>G_gK^dSrG0WC'e8/,m"@Nd6H)emO"P5X8ZGK+Q4?V-&PRD[mp*.qQ_dNs7l"#)QC_)7$t##2(NM(eQ^H0KP"Y52K1c@&CV+9N'NM%-hX7^=bWLE,eCjnu\HV6uC=JCC'K-`b6XV#;/h\[!6lWF-%!:ddunbqidD(5XLQ(Hk+TJ\W_$a(ndmsUA4K+(?n''sDR!tr^IQrLnd!'a&[`j7:9Aod@#@-kqpuA:TN[M6:!>=5[e!kq!_L,capHtjQ3g]%[o^oE&o?Q$`Gj;#iV\-g'C&/K_Fd$K.Tj<Bjj`_b'i?XLJ%)<LuJ7ib:6!>#h[![1EoB#\j/7.fgqd'FJOfoL3UFp4"X\]ENen1n"XZPCA>f7]/EXndYW1MuR/?2ghn\>sT*T!0]$g9,2>p2qb"+GI^S(UJXlj+s:%;Z%tZNHGl*4-IKkhal&X56)c7Gq44tl;6cn,KqDdC3lb/XJJ0()c5H>?"A=.-d,mdI[Qp2&Z<b5r'6#mER@0."Vub:N>6'9j_=+Jrdilc%e[WIc7#^5Y]d9&rha:jR\C50Ec+oE'!m?D$o':dQYOV]Jcs@nLn-2Cq#"S>tbSg.R5).jr''6iddiU#PqFbN\R-PnZ63KtnlnOdj)_n`IFXT"NCNjJ-3T#ac8mE%u$`*tNpZ3]23%2]^?:Lp;V6fh3W(uPL(;4+-S';C$)Vd6lD[dKT)7'H%Smr@Z+d[KQo'qIJBGegHZ:Ea#F<bWMp=oC=ck5,;cMG7Q]ObE;`u3J&)SE5NSKf)0<c6kbmDri$Dd!=KYL[TW`VF%OEHNZm^(6&*r@*>FEq(0QW*\2bL&qLCZsW&X!F"K7MlFX7$eYK>@<Pt&GjFl-D=DEL$>T.aui+EFg4P&j#k>9]TEo$%#mh&EDY7'a0q/XO0?.&2s?C9(A6^LIt%?&I`RD2"+*$=Ia#fE$?u%a_R]M22h&1Z=):*X"^<H&4fd5m%Q`B&Nd?it\?]]&Qpb=aN=";PjhoZPkAk5Wad^Z%esbc87!jTXQ5p"L06Y,&IkoA_)f*9V-&ojXEAKFf2)C;&qS)k^R("I$&d<W27n$U&c+ok$pYI:%4_[PLm4si7"a%)rXgD%tjqjEfBugnf"t;j&3g?.X7T&-L.Ar^+3$/r)2pWdL]I#Q2p_"?X[F?-&LJV@&&lop09mXcp<UF"e.W<$k-%o&mKG"!_%WO0N`6ec6%hZ:a=+;>-I`fN!.BBgoI#1Rp#pXU8f.7+^NIRUid>q%$TK=NqO,/t7*$J#QLOpthY+e'XF_:qAZf0iJf1`5ie?FeP+"l+IeY&9\S8L%PI=NHm9?POkLnNl=i&gYGp=!,6],j*iREq^11<HpIMA:6]u\r-&8@(Z'pko5uO0+YJ<I5:TpsEb)1J3`r$W$*"5d.G*ldJ,8L9@55(m^ostnbSH0:a2f%9*eL;23slk)m,f%*$qi-B)?kZ01p=tS8maWBSejj]lFf_?B5=qk=l`=LB0,:FM*E_arH0D#4i!-7B#IhaD!-,rSNla'(V%^CB=!b_OdV[nmltd16)]E-9D8g)HR0&aF7^)cArbkTN5$Jo;!UhDfD78lZptVMj]tTf]lF'Uaf9s+@>lnDDQ.bl,2$$nT$!,utCMs(PD][)]eL@mD[Os\8()#Op*Bk".ZAC)UMfa\m5JAV08l8"NM/hpSQtZ-POmtn>>`H,rK\f;*pQ0;pE.N-YZjtSr!Pki,kONQ_N<$.MrA:%]`f9+"C"7pCn9GJV*7RJdctom(etjSrfd1+G?;Zpg2*KcjlK\aSq+b-C;+Gcuk#DRGl"3=]5Jh8>,o`1qD/@7kk4L4\S0h8'B<>V<)ZC,AM%_U_)']OSAsDabHH(DL2:tEfL$I#cG)m'J89=sR+\nXV?Be>L>rlU83+"sP^LPo9ZA*$d!]ep[E\3=W#]9j^B-9-X!rj"5[Dus1>g(QOHWd:HtF$C=0IV^tEIn'#An2#=iDD[&\RKcIbeAC_bhZ;<)d@j\X'$KNQ2QVY/W6-Ipf@:+l_NY/\'Jja6W0g;[&^2tm&D#@^_VQ8u!&?8l.o(s-<#u=:\^>2RtU5;/fjCageW_:i(C80U,]misJ9=F94aTrT5"=NGot1DPKmRLZ_>Ab[T.!Z@aloB:bD(6>VQ7pL7Y[t0Q*%)*7#q:OD"[BU@HJNS\OdWq&jB?qu,%t7@71a>]=],bit32.bnot,table.insert,function(F,r,o,Z,n,L,c,h,Q,s,p,I,d,u,O,M,P,j,_,g,W,S,a,x,z,f,b,t,U,C,K,k,R,H,V,N,T,D,G,X,e,l,i,B,q,J,A,E)u=n(F,3)for D=3,1,-1 do u=n(F,D-1)+u*256;end;if u>=2147483648 then u=(u-2147483648)%67108865;d=o(u)r(d,0,F,4,u)return d;end;e,u=n(F,4),u%67108865;l=e//9%5;if nil==E then s,Q,p,I=c(14248,1024),c(14248),c(2048),c(2048)for q=1,2048 do p[q]=q+(2048-q)//32;I[q]=q-q//32;end;E={s,Q,p,I}end;s,Q,p,I,J,i,B,q=E[1],E[2],E[3],E[4],2^(e//45),2^l,2^(e%9),2^(8-e%9)h(s,1,1960+i*(B*768),1,Q)d,O,M,j,_,z,H,N,T,P=o(u),10,4294967295,0,0,0,0,0,-237,n(F,6)for S=8,10 do P=n(F,S-1)+256*P;end;g,W,S,a=0,0,0,0;repeat while H<N do D=H+f;G,H=Q[D],H*2;X=G*(M//2048)if not(X>P)then P,M,Q[D],H=P-X,M-X,I[G],1+H;else M,Q[D]=X,p[G]end;if 16777216>M then M,P,O=M*256,n(F,O)+P*256,1+O;end;end;if T<-199 then if-237~=T then if H~=2 then f,H,N,T=_+1422,1,2,190;else b=1961+(B*(j%i)+z//q)*768;if not(_<7)then t,H,U,N,T=n(d,j-g-1),1,1,0,-237;else f,H,N,T=b,1,256,-237;end;end;else if H>=256 then z=H-256;L(d,j,z)j,_,H=j+1,_<4 and 0 or 10>_ and _-3 or _-6,0;end;if H==0 then if j>=u then return d;end;x=j%J;f,H,N,T=847+16*_+x,1,2,-240;elseif U~=H%2 then f,N=b,256;else U=t//128;t,f,N=t%128*2,256+256*U+b,2*H;end;end;else if 43>T then if not(T>=-174)then if T~=-191 then V=f-A+1;if H==2 then f,H,N,C,T=A+2+128*V+8*x,1,8,V*8-8,181;else f,H,N,C,T=V*258+A,1,2+254*V,-240,V==1 and 181 or-199;end;else V=N//2;while 1<H do K,H,V=K+H%2*V,H//2,V//2;end;g,N,T=K,0,43;end;else if not(-14>T)then k=H-64;g,T=k,43;if k>=4 then R=k//2-1;K=2^R*(2+k%2)f,H,N,T=K+1040-k,1,2^R,-191;if 14<=k then for D=R-5,0,-1 do M//=2;if P>=M then K,P=K+2^D*16,P-M;end;if M<16777216 then M,P,O=M*256,n(F,O)+256*P,O+1;end;end;f,N=832,16;end;end;else if-90==T then if 2==H then C,_,T=1,_<7 and 9 or 11,43;else A=1447;f,H,N,_,T=A-1,1,2,_<7 and 8 or 11,-199;end;else if 3==H then S,a=a,S;end;S,W,g,H,T=W,g,S,3,-90;end;end;end;else if T<181 then if not(85<=T)then if g~=0 then V=C>g+1 and g+1 or C;r(d,j,d,j-g-1,V)while V<C do U=V>C-V and C-V or V;r(d,V+j,d,j,U)V=U+V;end;z=n(d,C+j-1)else Z(d,j,z,C)end;j,H,N,T=j+C,0,0,-237;else if T==125 then if H~=2 then f,H,N,T=627+_,1,2,-174;else W,g,H,T=g,W,3,-90;end;else f,H,N,T=2==H and x+639+_*16 or _+1434,1,2,2==H and-90 or 125;end;end;elseif 190~=T then C+=H;if A==114 then f,H,N,T=3>C and 1155+C*64 or 1347,1,64,-14;else T=43;end;C+=2;else if H~=2 then f,H,N,T=1410+_,1,2,85;else a,S,W,A=S,W,g,114;f,H,N,_,T=A-1,1,2,7>_ and 7 or 10,-199;end;end;end;end;until false;end,string.gsub,tonumber,pcall,bit32.lrotate,202,buffer.readu8,xpcall,bit32.lshift,bit32.byteswap,string.upper,buffer.tostring,buffer.create,math.floor,string.sub,buffer.fill,tostring,buffer.readstring,nil,[=[CTN|.kD@R%Y`%FrioE;/0""0&bYup'OIq=Gse4HZ!DbW=g*F,Tm(bJh/2lUEBWX#M6U$)3ld9.rYq?)m_QB:K<kr6ng]4G-t*4<@+dZ*A\mHl79Gd>/q8'D=@*;O(U&13TuKYmoa;-H&J.Jl.#:Gi3KMV7'UBF1/Z>Qp7`5Xe\PBjX(Lc<L$rJBtG?(<nKMpgDa_S:ct6kK"2Br>7MR@0hQ-Y;_'ciAlFkI?%`68hK$\f1J,4a<hQ/;tAH8e*#>Ds?&@qe=p;t+pg-ssECIL30n"[`muu0jBD*_$p`%H20Ydi/kePZDC)&A7`>S<>Fp-(%kjeT\&I5Ekgh=j;"Lc_>bOS=8]>*7^CoXX4P]Vr=@IA7,=74MspU%H/0I=;^\Hp<!oS\'s9lu;A@]\tF*&_#!F<KUDo-I[D@m0*!JfU/jpq\R'd_Jh)qXe%Ge.:g)!RTSiIO\&R#<.^?U%ZT-nLTR!qhNK`Y<NatEK:7UlG5Flu_JWF^>W-3BV`(FpQ;G<>d6k?C%JtH+.#=8ul'%t(,I2r$kmctm[#&Zi\-WE206sRF!9M12Y1C?4Or=!aud!(=I(c@%*fdRQt.4>l[`XTi<,phou),\DpKoq+8H:j$<=]]Zgg8n:0Z#?8=>jMr4b,Z@J=9b)F/fl=4S_ojV@+Y9[n3f4OO&?c!HMc[9090ot1GuV`/HZef$Nn+<`5Ds?HkakU:VIHmbMj`^c`*uaFT'`IF9WXfba9gE9g>(<ls)8T;]K=6J2BVcjYIcN8<n5$37I6JRg>'p%C.jS/r4AJ%1>,CUpO/-cm57"1JPb5ad\#nHWd/^H]fd?eP&FXTEX0C-^4@$uHL+H&CfV.J=Ih5RVg]r9Igj>q,R5G"m2FmEi'ZokF?I6'O@?C#<DF74U5f>A9<0l6S2@rX.B`C"U^upt&6C)KgKYDBOR\nfI_()CVAgN>(5%R<ghjPR`jS6OG>(\4mkHAML.eI$+J&hbPoLBdoc2XX/1+UmPG.&KYmHd8&G82;*f$&drR-!e!X_c1[[*n`^O6uAkd2Y;T#jYV*bPAa0U<qBoV8QCr4e'tuMm+R2,"YK@(pIhfX'FIj*M@<"T(@_5[R(%8#F:'l`hL3nm#!XR/KgmHtP)&E?eP25Lebo\h!Y]h+4+M0I/I\8a,k]6NOP`K=1,@'k.e7n,n'LAg7u`,ro!+K)ASgdRDCAPdUq*..YEE2hU.5o579X6#1[p:?92=NN.$*la\demmlKZG\hT!9dLCIqT0?.iIV!)1R[n%Kr?pXBNPP$f>J>TSh]ijrr'IksAZ87mY,S-e]jPr\tK;]Y%-pPr\E2M\Uo3,D,G;tQ#\%8H%?FWl79Png+PP65uAJh_T?"1lo<,+?+f@7/t[D!X)gDinm"7%s*>?I]]B`!U@\t33[8)ZPd9LZW<!r,Ah+(WgkO;*=X-O2\MMdn.el_FNp;7TTtTPJi^UEC4M/$=B-K0b14Dsfulp>^(R]4%*/fr8:oq1^T%=XtrTjJ3QT:MS;cHEo\b>6n5/>I#q6qp3m:a($ku&=ffa+AE[R!@DT,`N`#9Ygg7[Y]h"&O0M]o]=e!\4k;;ECo_,he[>^cF3fYm#Q[)pQOn?BeL;YFALrElt/%('CQ(=.[l((q7PW,0^^re&(MT/Cunci(R6f<sO6/`4UPcoSP0cTh#o"D>\quKL4=O"`6<A&[bmBerBsWNA(_uVS@#f&!=\mYo=7QiX^duND*Om1q016q$07`1m:Donkn5uZp=U=:AYG&eTjSWIpP3PB+eT"c:+LLU3Kk!C)ZG)%6<Mi;""LOBKD'pT7P:h9,or6DR7_'%X&.egi0e7?f@rgf?1m_nABqAjdLr6oD#'V(oJZ"Z1bbk6&b$mqK6[>-8t52$E(`nop+2nm:Cr^Ni2m)XbAs:AX[;P(g.K^AD,O<XVuFbtoo`TV0elql$Mb^HD4Kks,q69IgdkP%2d+iK5DhICiDu2J\n%#FNsB%S.-2*&H1d+uq5aAE9IutG&XkTA;PU.:lGs7t'(%H;bGqUc%O6L:nEUI6?mp<J3D=])rbMK@1M`Trs\)nd]>uM\,kYo?5"U%CC9K6'f48AO3/ialD)A3sI(DgG8je$T)FZ"tq^f)h7-*;]0`2jd$LFGk@9e+8rA7$MmFt^PkXEsjep<6j!W^!aiOm03'ZFl)IUFdq-dp8Pb]gQ0!ZV^_6m#mI84O(JbTsGAQt<Im:!P63"Tl4Vq2dC#/ssHLOOZ*/Gt2qc);`02>oO;W%B<&tl_2D0:Cda7ETC\5^Pq<oju0PNQ!UJ&4<X,S1O!!TG>W_nT1@Pkop?E"4iu\IM]Hn2:/;*9gInPu6Y-]<o*F/[3dWJl/g2K%8bJ%6V'I.ISER[$pL0+*p84Mj\cX/`j@3!f>8'E_pN-!S"=[1-mM>$,LTuBia3rjk&a;&p!>aJM6eLU'Oa$p>3C4mSp&Qc2<eq3d\o)<UXi&05KIPWnn%8\QZ'I#e%PMt&@1PA]^1R4YbLJV_p$X,9cWe0+TQQdKH12+W2*Zh&WFnW)tNZK[]pY#(Th.ALLVU`ZnLP`M#?b7o?$Pq!"KlE?;.]j`I5_37,,:fJh7R:dTrHZYg_uR/tumg\fAoNNFTlrFX03PT0*Vm]T1t![niA1oj72"ZBF^AK>j\ei>KH=trUs;&GGZ-H"!`[H\F_ACm@;_m@)#G[]O:n\m8:^p"1jQ-;Ob(b'=`4[aa2,j\,_T3ptQa#aJ^8*9&ikTi!9*S`<caJ_@NC_0T&kP^eI&`8o3csE>3^RfI:\"^$9G`^6O0UCqo9nPo+V:"O$]G[p@)lZL7beW7o+W:u(UE4(;=3;))e!6I3'J138:41<X\D'`%t9-&X_X*+>c$gk[p94Ab:NU2h>+YE]h;]d=.$HI5j^1$p@4.pZPn!%&[L14qD?0c>iN@d\8V+cjEmjP+7/7_6htk"Z=f/RFHWHZ[%FPIM^NRe\+)QPh4:aLIkd\I)i>0X?L8[51!pjfi%!aWml&[0sdQ;UeJatT7K41]3ttS51U:FGrubf0N1a$d(ijj7B/D0hSs)4%Y\W8jG.UQD;_9Nj$Fku,EA(<5n]FmQ(FmQiL<7]Aa]6/e1j"2$Ym9>c71?.A^mr$U!po=qad[i80L$%I^QKW@mQhcO._nq^'m.oY)Et%HSMr1[7&ieVVG`BH+OZ+[3!.DQhktY"7L$a3[^rW=uX&R&sjrubBRDnU4Mak,2M62^i)RdIl-c>VojLXUNAlW@fC#%NfrL+6dKtl(5Aj(e`D#IB[V/0onpJ*k:*lfj`D*RZaim[UZ%QruIZWfWqW+/N,KEMo;]fqhs--^BO`RnB'/H@-]#RX_Pid!k%$)u!Fk6W%rF;CZ;d#.d*tD2"sqa^=p$QT!US!3:k'(<h@K(EqS;frKYrs`2RG2%Qt+R6>bJT/[n;n7mHgo!#.H-m:Qoc3Op8";tF$9thcWrlkH/h66?2:VDIu;A0X&=\$2hKZ+ul_eb]DA-ZlEb6?3TSk2Ge)>emk\j!H*^l$q]K4\p[e+b8rEA5XG2_<3<o^1h#Pl\\jfG]%<s=s\I\m>*N6Qu;C:##k7M7SP%-)]($nN>Knl.I,#CfBm"ekDe,=KqHW'gFqo0e/)VU>cLd;cs(G3oFuI3L\nlp#Dq)$J>Lq8I7POVGWIA4uhtrcBE2uIJ,Pt3@!aF[&:2Zl_b+_s[&t*SG^*Et*:l[&gGoaN9muQGCV[&CAtAHOVTq4Q(5=uSUQfKLY-oq;6YY*;hJ[-Aebl!<fH[LGImdGV[TXD==To@5:$iNa]OiOJj7"d^VJTg57$)`n.t$2%j_TX_-B\bp%^CB=G2-mD0$7lbpZf4JDN9F.r9^I8HsNAr*'&TA,K!<XsPakY\f'kh9bkF^eG5T/OWF5*`-O.ZedD"bnqu`kS$Sr%PpkC00aMH(']T0gGg#ZhO9>hSrV:Wc&2g_j"^>='\oIaqM1<Z3@bcB1FIGn>ta^FI@a2,dIH,VZ8<QD_*-Bg(fsYp=W%H@L#=@,+-%p5=Da6;R.:?bC1.-kmR$)e_:Gap^i6,+AeaGhb-2pGHcW`bl4^9.U$fAZ%^i_K!3G*)>1;E0ObahI)=8OW."+O1+QsI_=LYUg7l8Md8nr;W/DEgC)d#Q,>,@D@B#Mqb$G^AKrU06K.>;.PV)fYgqY.BZ?&ql$.=VNFqPg+;Jl^1S@XTjC:D].C0kq4`p>QD>"3DhcYUF,U!aj(pS1eaU;RZ03h_aRdYrrfT#?ZPFqi>m2i/lnCmOcZj4!PR)PaE@59O[sI0;,*%mO;[k]!hJAfA%^+Yi!r4q-e:ci2sGeDos^9Ct`_dkV^3qbV=Mdcu*F7=,qrWg9dhLU45+:r2VRW1Tu3=;:[U9[D7;H:GKil1`6Gh/$hJ.'*0TX=WUW=nnNN;Lk\eAYatI#V(ifoX55RXblE_TJVW\+ia8%A#C<"93>nJ.DkSkc(ui5QHng[@:5O7K7Skl8hB2kmS$=963;]<F^"8I[?1$*AAP$&GKRsR>!8'60!"CNX>jihP.BYm$@>iahEHD[P,'<W-p?X]S2UO_L[AoYV^2sB;g*sorh>HETRkImp)]DB@hmK=/Wfel/I:Ls,;N07f1b+6XQWM+D.mZOOAJHQ<$8oduPn[p5XZQo9U^c^`]8O/^L/o$LNEK&]2%6TFf95bQ>JJ)G;^mL.1XkK^dGJkR*Nii)LM-9u!$Q\fY!i+</b49>NbL^pJWToAaY8Cq,GD$8"K.#K,3[/jqf=$MF?l9#1iTD@I\u92HAu)ESVU`8Eg)i%M[qDlV4QNGRana_8lruIK%T+Pb+Ga:gn#TaY5F<`G[6i2I.8N/QCI=M<G/'bk<inj\]+V[&Hu#_q>ssPD>%9nkNf1_`dDhNOMW\W]Um;%>nXJ,?B4o5).h\hSHeH+<"!quSX]FEhBFKBS(2ghSLF."Xc7*VoBU$9lF#++88Dm9Ch!r[>UG'+lKO"c3;+[2D_mct=Sq"6m.k>T*)_L`a'2Chec);9MMC>/@(1W(iOoV/(X3n\LP'5d>4-H`k;2pkWe!(`_S:^>=AI78X*B_&+#%.7>!neZ5,)0o?`3RaCns!]/$#]=,X7TgEZ.[A+KOLfLM-R2Q6,JG#h%.pPNsatF#dKd[GZmd?(ch)DSi9R?X-?(CE+u:H#cs\D+pN+iGUX\pLU1*j4np2INlc/j:K.M$G^DKq*)jfQ>\C(D#F5"Vf*g/Y([PT^iY3U@#QId6Lg?,?F'XUM!'9rYen[,riMqMEn!?.TP!Ad&,lcSQasNm/I'h"\!7MnF#^`.L^V13Z#,fkf2kZ^rRYU(Q=\Y.kY#4ah6S.&'bJ#]Y=t]QrI=n6Jdq;X2Ts85":@_\d\JD#YbX#I1SjImm/qKah\&hHB&cP1sDUg-\QnVTlH%!L#<8r:/S'\p(UI;iF'lHAX,[,)dlCnkXU5i^[L@:b]AZ!8WTB>I0#C+oO81E50c\P_(N;Fp(orp8):rk@sq5@RlckB,9,8<)&"E94(j4#B#%l=h:.ks_k<V>\2-LMq/2OG![aLH)GHqABGlCX(K_R-[kqE+Fn[+c4a^N.@6/BD`b$8m<a#a'aX(9h9MZurF?pX$.%)6(*E$dWZih(JIt+m$0db2R)bo*>dA@ZSl,kgI+=#(G3i/\bL>gd3fU$Z"PcIE+5>ItLBnp6J+3OV[09b>$5Mq)H8`.\?cHE&(k+#L#/fnK7S[bdf=EHr1Vn^2H'Mj<p_XiN#=M!ZV`[\<kt]d9la#t:"(&1Ent;V*&00m4f_i#j$ufe)0,Ek+@5NZ]IN5]K+HZZlZri).u6i7YGWU79!te7/`&<\:DhXMQ]t\?%,[7C-^$q?+%jY!Mj>.X4<&lkN40T<WIpLh)J(i7ns$L=!N,3+i4!9^WBia1bIB9&GZD7nI!qhr,C't&u:I^c>U3#erl)MLO,'a#4l["OVIXT^-KPt(K!m@`BGZ\[5\[AAoZN0^=?&#ge$DOB?\nYcdOSJ<pouO#o6#T!7jhX"poZ(fAUt9\^(("Vs2m6`e\DN^hmD]pin!._=WnSYcU/FMKVh]J*e,Y4E(&%n3YF4sr6FeQ#$X+a;4Z8M%Ml5%I)m.3kM@nmA<JdE>^8(6.h[Sg@CL[1@8X!F]L/AXCbIK%d_(LY4d6V&oK^i!NK`"Ba1V7"6J'EoEu52E"i0+";6@jDh1N<!'rG6fpU`+WhG*!RHN3!H1Og3V@U/N(,f1Snh6$>87rWD&]4dVOKAUuKTD6d1V14)D]+"rT1M6uAT#U)ON9XVVG@7]JKQg[FPGNtIm;r4^?p[]LGjnA95nDY-@hT<oS1X)qg9hQAUe=6QrB/4C[VpF>b%G%;c"!nc>Q&,Zm&7MD5T70hMR9Z]M9Z;L\]s6cg_=F7PE7!9kN+("%d;;0MOA@B*<#GT#q/>qVF3mPh/9>eebrNf=-7U)]=7`;+tk2u/)=hJ<ri<B=,U<Y_<c&tP/6%0_>$R.QtBBh`SktW7,Q8Pu]'T<?dh6/N?^ug#J7/YroS%AYBo]GD*D'aseK(-pqHF;$UBOs-Pa+`EA3Z.oAk"e\t;,\jfiu\n@iPapGJ2p!n`spL$Mq#I^n,]qo)X>[OtS<I.lj\W(m[qG7cDgLP'\l62$ED&39=uBsH4jY^lb#5*6$u+H>AldlC#l%pL7tnFot7Y"BNG!<k;W@ctnWZuQnY)[n%=)Sf>*l+'Kdl).jg/s8lWh(Us3PJ&k7:E%iLIW`\k/H)JXMO6QXJ/R/_,_l5\A]L/kgN;&rRPRpX2[Qf3f7X1iJG%GkQBGUKH,eJ.8Mm+S46>L41s,,K87es3nl;Zf!5[\@KA+3.j:MiK,I=+Q'&CW:@77hce#<u:mlROEFSbKsQ=F.:"s:\[ap$^#Q:U*h[bFVe>P2R?(/2%ePAg)cn0@Vli0A1RQ%lhDcQoPSp;(K1&.F!sfe#;:6mbm55GMN7Y2gu8Wbb(mbU,VV,nL)X?9pqR-m_.=2n2(fi%jJfVCuQiogs(ApFuU[&B+8(K`C]V*1eP=QB'X#OV0Ctqp$"+BmW=/2?]ne;%$#b([ZAnZ#2o@t#`\Dt2g-n)#F\\:-S;L8hHmlo+\[d:,+]!Uq/tmcHD`Vh.W])sifG)D>,T(b=13eF/*_VH$u,`VV+<[#o+R(&@>lm.KcVfdcJi?7_48dB"mei4ah/":-HmuYnn;'Ss%c"To(]cC8n#+GUI)/I]T^5l<M"-Yr)%fA)qE4KZrjbZr>QD`+B/-iMmtJEi"0OG5B!*bp(@0f@Q/!u_+)^6SGYm<aUbIR;-r>q8eM.n05Xe"DE>Cn+#I5)!_rakTo!`5Zf,8;`K&`)Mc5>"CRR0Fo9S97Rts*c@(1`rqp\sbh%Bh`C''UVN;:p:31R'%TN;`Qg#s&)bK-'bAXf8LK3:ae4h86V^mqiDnM@>2X7Xj7D5KJRS!L5:hk]a+^='Ngo8T9*;O&(/"Lg=$o+O3YVB_^?H,$>ql5oGGftEPdHi_S`rQqb&#%XHV+NYL%[6C=G95YNGoh/NeNTrn7"rNXfC@Wp'I!bI8R\aIk>hKNr6@-%Kon<3QhLgaPVA\iZ)CO5fji=.K^,'S7C!s:U$mca`ns?[p.J>j<\7"-,9//<"*o"1%\3HfT"X@h>O^&K8l;bD*C46YC!ndKJ3_qKfTD_8b[Z2WtlS.Xq6A3:]e!dd,BWXfoTSd^eDZuAPs>KgAD>HYr>_,cpki2Hp%\fs6I"hUQA=Yig$#_!EpTh!X^@lsqXgG8Dsb.[b^NDT"qLSdVeF;gWgd^j@P%qeaJ_75`&VD6aFF1Wn@c:,#r9p6:"mS3\qfVtSie'kf,@7-FbiB@?"$pN!R^d+_b2@nCaP!f*'20(8+W,"DAW&4=d`(A6r1[8+4pT0-"FgcftAJ$F=6LZU:3#3D^dLOZ+c.T(i'n;gitBA^^W7e[UJp-GIB]u'3Jn#gWK^ql5k0)bkSub?)>.H=SC,5N[gKNdli+G4i2I8V$5U'IX0T)$3d/c4MJ7)_nG&a/=SPW8u]:Dt]4"k"_fL&:kNS5<RONnHdD1SM";!pCJP*bg\0bToF2TV5/Af!KT[/+&HR@p!5f`P;^X?K]Mkp+?6NeWT;"#Zeh;&s=gN?M(8_\mMZ6J(JM1jgtU2o0r6j'D#&m#ok&odB+Wn=<]`t0H80WRNT_>B=tA1i#GJtB([1]g?#s'hDL="f"u<KTlf6o_MY/uBoeY=%+-/]-S*4Ur;0-=+E*P>'fkQ@FCf'-s?b:D!:&o6DpU,P+DS5tc'Rk<$j)/[n(3U:H?/_6M?caUeeq3,NohS9&Lh58D"R.b[YSI2hW^Yt\phSr]hM:>Xm-lJ]s8Q&4i3GiD/af);hCuoE]Bqq`pQD$)4&9c">@'NmNF7kpZ^jAGD,7@s1Qn]`+ZH<VD8Mg(ZX=6Zf36F314?f%V*!>rEb`iuJBR^ZbM]_4iM6a>M;?n=pWoSs"/3p"]m:1207t:_]Md`S'amGP0"<:dqR)uG>,;>`ZHS*TUlI^h_2#@o+XDTit'rL=>NEtJ2l_o&juDik_4p!4:1c20!%UPs#Y871!Q/E+_>X,nZ+j_0'\ORD>4:X52dSCkoD0&Wa!Ib:pIs:g2:+^*l&dU,egBB>*lo-\_B]]5slSIM2pJ@K6D3(i+S&gNWB+E/pS`ST0)2>l7<jUY("EJ*E(3S9-uZ)OSW"6*9&gI'![T30$=kb`0F22OO+j#rZ;uHNl)?'a>KRLPnP(/Bn/e)a(tj+0SGIk\@Omu3DH\nnHI<Hj`el,dG^L.p0=11DWMgf$n:lOlTs!3fG\)rkbMI[E05+&q%Db`==P-nI<F*B2gCWUk2l<9FK!A\sK5ZJH*?6uBUSG][6iL\\'Dqm(R[A%80Vg2WKU4F"a]Ef'*pa\)buFH>YG(J.^u3&sd>#.CHfCgsm'K:&_kB;>aHFc'8!9;iCRQ;,/0C5a)d0p;s0#t=%r1LC`sRAVRnc7/hkfbU[+GU5C)leEp$.W_QMGqW%B\]L1;,q.^<Eag^TJ)I%emSp7N:t(5O47JKlSm8?[%JY7Wq0q11VM#KTu6h7P)O;rqC+n5<s3E9qfeOe(I6c>A;"JQR/@/(rR]?tV6>Q!ju,K<<2q7KUu#KMpj0+.<W\Z$2L]q0.`QgZkQGb^`g4@eV@TRC5#!%X>Q'jrdh%RZ51TcNhV"iO.2V>l@(0fL,p5<)8):Eo2_S6Z^g78lsndNab@P1+"BjWQ1uSK=BJHFn/-IdZXqCI:tnSg_@6DnVoEAQrQ6$o:aWA0$6sa=e&"ui:B7XMg<nMp\bY4r:"B]7Xq(]dA1e^M4ccO--4LZf6p4U1MQj55b?(e\'eZ3;tC,;gC1@\=>_Em4)Y(-MYOH$qj(YHmd!970LpR.grmC#g$o)m;7[Mi#:L\Ue4Xg"jr#^mPS(*-W2W;-ak$GrUiJUOU\XB#a2EJ>KE2`\u%N(!82D"tgi#)"W\.+6!tg&A80URQ^4mAkdT_TPs9#AjpOQW_C2a:[g9B+7ZRQbd[!t+&MDI7;@;h@EY-"<d`*O'FuBQ2@nrqRRaK[Q;r+QCH"^aoVGA_oKWpmI@"2f"V(1cJ_sc.b]/c7&Cd-07G7IB[gP;81.5V36m`dp5M[a?IJ,h9emZp.7U6!*=-N,jd/L*gN8JStRb5YZj7"MEAPg=?-WmCX3/#X)g[2U@G!.JuB,Be\C.UkR+JKt[=5:5O`*AqL1][(`AZ;2.sm8N0n9d_NW_V78+-]n+B>,M`-SL<nb9=>%MG(uo8u'g?Ckf_WR85p"$9!c*e,VuE71q$]7;LJh"^<8ZcamSpIQ,n!0'8\F"u@pj8ITTL1#Q9?B5$GFHZ:'%IHSVB\\^NM#eZKK(j-pbctq<i!e"Mr?+ifOh(2<Fc)_ZEUho6B!I>;Olf7W;cF(G$>kJk;rRd2GO_4?]9L7%.CblarYJT0O2F(eA6O<-X^j4Un)G^pdD"7c1Qn8/"1&Y8M.j*d*;GnW@47$R^FH'r:G672+79[jTj6W+\X)&=8+fIHbMO'hUb9STs\^Y[Pm9)h$8N$-;U`pM(A@<rJO\F@H8&NA/H^+)oMmX3(nLh21j2AOLP\b-l-muf.)R/mO(2s=@::5JC+m%W"CA85@cdr>m%e-_V'_+]kr&'3Q$4`Y<[oT/5K+Js+_HA<6CKQ<M,Go9TZ3"YSJmJiq.!W<1m+(cdfN+ZJBWsU+tN'c&Ge9"[ljh.SKCT6Gr9td)fP4d8m.AM@B(BG_eAM9$J5:rmuFP)I'`Z.ttf:D>TB_\qob%uCK.$qTYPO4KRaPt?'n2p*>OcNl-c'pI[qsQmf^6rOJLf*EF.Mo"CQ@DT-rrI`)#5P69@WAm:Rg_"N$'>!-q9Pn"ou-@4,PI=a/IQ>Or3lpL`XV0d+[W=pSaJXQlR`djXt(DVW5il5I[oWs9AirE[-T5g=-.Pu_148+`)&?P79/_%ab#Qe@jAL^d0;r3K=^%f$k%G`N!T*!qKA-Aq>,ma$BWj2<Vk;f5#9DDi]*?a!O+'9KNa/u9VqQ^V-IHO4JYB@>bXcM/d(q>$kH7AA<?:oBbk>c+L!B;o1^%0S@@>9)@+"7IIU<AX=J=nZH[D4fL:'Ej85%[ScAL`qD`*lP:JJX/1<ceu'h\[rSRLmu/1F=tbC!XpD_s[ej=GeOXs[:kY$YXsg<"95)QDu0gSk`7igY,UUC)+3MFs3L_S/&31ou#+SUK9f"+)jXM;&h9n0`)g8R@C!>mhN7:bVJVQ;agk%N_6Ch6G+11t&#<;WqP'_3NTG987od+%]+GIg#Wp$9<<P`sa\e+.7*@V<fS6V+$36FccBb/T#VR]L[Kk05CsrOaH6=e&:$#uRgoji,),"%Y<@.0Y2Hjl%QG%OYJOQhocEZO(_WUBBV!^`CBN)OulYDa\e*#h&lYe24lPgI?(:DcgTo.mMs`5#c<,AK*hA4\QP-J.h<e\OlHIXT[-T36;45u#TWt^XA%WrmJjUs[Og!VI,%#*J):XaL+,`a0a.ifl0dL8aB:P[DoWgn(I+nFPg$Zen^bQaI.P$a:`EV@aINRCN`/3AV''goa*fha8hl/4^3OWTeFE-V@kep@2%&:W1k8g(a?.58f=UtZp1soc#PU#'U_GJ<GGDBd#:+fqNe`Z`]F9X8.1COkmlles1:OVcX=Gn*rG]At%Id(oWY0hb5i>7$iZi)lVrZ\P!Lhc[np-n3Ncn$<_?F\+?pdUEL]0oMODH9b+<g1V`PommI,RaE6a$sdpQ+c]JY;Cq.cN;E1j)>H"e*8OV2)^MZ$&te@le4t$bTG9Bp("U[oC*N'TR,a`"&+^C[5=o-uKgpgBor*\?f0e[6#emKKbi@'lf0IE)$a]?!HGb;=p#&d]T*4X5r8JE()QlMJ'b]R<73#+aDj#l9!*6e6E;8=\(hbc[2^_CZS?3`6E@7O5b'VCgJ)[_9e2kq/,=9u7EHPH@S`65YJoI$f(_>O!qA6t!XO=ef4U^-U>*#lC\9pQaO1OhDCk$U3YOfEXBPW)=Q#tUU7VUSAng-UZ&9lKW$QmF<;[WQG5c`gI-#56HF`^o0hE6t4?2b.4NRpthccLA,8QZ?9+Oi1>+\QT_]UH!.Z0]c=UD:dp(sTH-fq&15.GtiSf;!]lrc2'o=fl"A5_NkTYJSW0\%_B<@D%k^mF:K$VL'ZI%mE^td,@^aL?/9\reMuH[5ji4@#)2ueBgKbK@FJI>@F4aqfiMu<'Qdskq\4kriVbbDEjS`pj`c4n,l;t;8W$:cL:^dg`U7g#"Sj0au3]nt/0m413>Ug[X2W?OOR7,M>h)V4D5&>PXi3`jQES!d(Gsj7CUG[jj8pA2k0W$q4l<X0JiQI8JU3F[[;tm/bTX2HL:-V_F>gYs<r7TKQRc$6fpgCN,-I@.]:at/4b1@YFf)r"1/AQ#>1)UPt(2gB-TRIZ/^(4^ZtObXUKFisWHXh`?5mjX9LN1kFP?tQ]*KmpqCIGO^&p$9S2GFsskN[:.N:gNGJK8g9Te3G_6sAXnc1Sh`*AX,\4"h.RcH_Tlh^Y@p2^$PImfi0WuPh&DUrmjlaH9,mm?cK%P1u;"[h&LBGDq0fKHCsW(ZNgtMZ;R3*FQ$A;>[YcUU>s;WgaC7;h"cludKmY)7]a]b.oeBDY'm&&jUV]Qe$ZUpi>9r$KRu34CogB#D@=9,WXc1VE<@"\%p#A5o&[J(KqE?@0T0=DmJ%F-A)W7'+RPj3(VB$&,8SpjjG+#tsf=k=>N]L>P'(0WF`_1hPFZ"1XS/i/E\=U!12Qs0QRVr=`n7p=NBFY1in3]):#[.2pWIdMf&meLJO3J#2Y,QcZ.P2=$2=96WXPm\'4F<p\Qq;CC=nRS=L,,(tP-8VS>t&aP(iYb['r4"@`B#'UiQ%<VmBtD)Yl2]"4dN'GW&gF*;mr^];1Gj('G)]`j?W".LoO94&%TC(k^<q9VGm&.*,[/?H$jg&E3hTA2Z6Slm@O7'1Dpe&S&%ou5=MsuUA!/\+@m!(CMgcn`.8$cmVGm%do(^%+AtOCpW@$r#-Z)Gm<S&Zeas\)h)LTM_3Trf6-:8ZoPtuH%8)FBF$W>tnFF*Wre<7-sN'uR[W3P.#XPKU8\N2<_I)DMKJ9gBj2It0-kPA3f\\;i1%q6`ps<'/D?1K]]2s.a0_:b^+$jc:.XCB[R3>$jU4)$gDh=E93j;=]Pa)JEhs"^8od!B@WTkV_]Ea"]eM;DHQ'%fS@O\(2AtP8kK9cW\;/50ph=>e9pBiOlNc$d`*/BtF]uO)IbF*e#5+?eCT1"R6[-4cIWEg4G(OsEG`oZI]NO>Ff0X<X"ib`)bI1]dd*D#A"/#J1m/s5F&[dGCah`I,cgI@DIH$Cq1j_S6[kYF3E7?UAt:+KN0YbrZTAb`5/J:b)&$mt0M;=sSb.aYpAMRC2D-;R58Y(L,EUE2+!p?b'XpU]V^CK?!)=IIn2CBAjM^!J'&[AN]2gY9Gq6e.1Vl:<Pq43P58XsDmE!'QKFGb@_iM58X&-'m-e4))ob:gT_(Fe\EXAM\Fr4E?t11m(q)AJoCsmUEZk/?hP6[TQXdDo<NE0:hI"Sgn\g.8?T)fuY@ppkpD6Ks\nLq#S,_@W(sjuA_[9[7\fHkH>Qe[%8*ff"?43D3$A[5Ucc$V*Q>U/D2Ci:[UW=TO&N(guWH/X5nI,L/q5PM5o>EA-k(!7/-4;n@0cQp_!"Wm;(U@5AKDq1H-i.E]EM*pM#WDPn%98E^Ef>Lj5"&4[i"fAQZ"WP(P*Q4KHTVHYKB$lIK+sR'+\2^qb,`>M-HRfJU%etCb@l4hD10$d:ntMHg.O8GUp^>>atl>-]eQ<TSS7og?"4Z0*tuY=\Ad,EB<eOfS(kVD#6'/33M-Vs6fF3<:*D3YQ1E9'E"1JVl$l-$*4%8o`8btZ(JhgSmM38S7(q7PZAKH5rbX;lkH/;ba_J@J>jHuml\CVq.)H?2bbQ;.@Igaa-gLs?.3+UhbCbNuR%F[7&i>0bBDfH%PcD^+#0;^>Kf!09'.<qP<M4]UBi4AVgdDda/+RV-R2'"5rFIjds+.UsaOl[<Q.^^BXn15/NbGYBmf!\#fQJbKj_6`fR\mfM[0/L?rrDq`f_'c']6<D:)UiCW=<RMh%ujn-:D^YB&%Ek[L09XaG9k"t?.j&?Ic'RnN9/M_rFR@G!S:uJ.sI_3ZHqQ0Mp4JKF*;r*A>:=nU]@4YR%;r(EKoK=&r2A@nOS'N4`"^uZAnRO:-1U?#2rp8nQjl&_(P&]moe67l$\EM2]:0j).2M^ZR#_L)+]7\t'(3"M\s^90rg*>:&5O>i&mN2A@p9o2)!?dG%/P^RM<@i0SF4J4WS)=BcrToVNr,$@X,_P?*0P=*(T7>06)!oj7P70Y(AV8ifT*m*5YKCdjnKluWoQoP;ZXjW9DCeE)?X%Q\FmliA`]u>9fR=`L,rO5.'Tk.I?59n($\ut!\0M/)3,pT>[2a!31tm3WE.R(en/QZ4Q+q=tOM(t#!Vu"G]3gC`o^HA=g)*[d7`r;'A#r*0o7Hh`:)>gV:0>&bhPino,g/[g.\ZP]/[>=$/$N+bX^WN,(XK^noiM=b@ea*(0uI,/6!UPh3O];eA'idLjMt<,6)g%^\2rSbKm\9`,P+XS7\(A%G1IJ=sh#h-:tM3qDD64>6p=!F`&n72eFTFo5ZO=o,QE3U5u=3_j^QA^"3TVcCK4UbrV/7UCr)-`1d4=HMS9@c4HJbg-D6I@`8+i8fVV*K2#C4t4Xo`cecKhS[B/U=TJ?6;`3gMInmsPSufpF3U`sCau3P;3./^E`]iZ^A!UC/01*,&8qKNu(iQi"#35G3h9olRj447sUEuLIfF$,UW4+Bup]Kr%NCY)ZVWdo&h,[;OK3e3"DDBO10mQ7t1>W(>u>*u\[3Y?NCHfVMnnHR3NumI>SA)OMm;`!0*?.\&E0-9+W1%7^p37F.A&`q`9nlTVIskS+,Vpb6b<RJ751rgk$MZ'`H*&^0l:i>3,uWUofgfVuK"bOT[lu6q1T<\1@JI*eIsIR6UQ8[2)"bqI6u&7`.2$O2tQ:>tLE4P#VB_^_6PeghokuE`XhU"O2qTLVbV^YR^-gSFu!@sg%1bMhpk2>^b`maB+YsH$nasr"5Ag_Q'Il;%gqpB_D+`s`/&01:>'^SJh*u\'WuI&&GYGS-'e]BLNb04liTsgs+2$%8h`@,M5gOG4%Bj<X"Nc8bBrf>\';**+@g2d^/b$4A9d\90D)'%hpSb"MWEf7rDE?@f;XflPJ)OA<i-)G]8F8DG+2X>;&^scA*WWZ[>\BIR1;iKtSls(8PT6!Ec67\6I`NCqeMupPR1;/YI9[AsA"U.$O,bAl-Wkf8.q`C[Iq]PCpbOAm.JErVD_f],-<B(8^Ht*oJ"Mk;7$l5!ABg*4*la>F!^'kct@&<u>sJ^kBB7+?u1ijuJi@Ajr]a?ge4W-nTAW"<_!k'5g8fJ!1Y0fN<AO5=rW,Q=WJ)K]U1aIPWoMcX1jkdJ@fLX-]aD*\N]!"BDWH368]%aMUlg<q+'=NdbNZS.f6(K=]TNtHWOGEU61'riaU`ZLRWT$'r&+2S9_0'obnA$)p=s'-uLc9&jYGF*QSO9@HujQRiX4&?A7[8'#>O]3a)n_SC<H"n,U0,kH+!`"4hp7J8l@$S;26AF+c`97RnK6Z_N(?h4TQ'VWkjQAVAA6O+Y'I=T(Ecge,H+H=F$]pH*%*\2eEstH$,]JFSABXa[s9&M(uL8"iiI6OPTr&UO6R/T>:Snt.(9r,-ESRmq^7ld4LCT7_a4GhH-i.UFW1TG:;2pKc;HU9j+2,bjjSPNj>qoo`_J7u`U9Aob1V*/<`D070K[1$hmT?>ehHG4Vd#H$J2qGfH[jR$1aGlLE'6[2^7(^K`P>L)k6eWUhL)5'XRk6>;=!>kTW:(iGYDnL?q`-qS*ea.j`]!`p8XC<AO*$n9QP^6%C<kV;d=QO\o(Uc]Q7!"_74se2c>-)Ya(+08k(\dmSNG/Tt8)=Q]1i0:CVE:@^G6i="=_E$18i;.0_b5mEN4'S&A/KFi?:J4=QhGFPm@T9V3JAfQqZ,D'lgu7caB)SCGRk[LNuoH:3nn$^ZTNVsm9g`j\&IT&IuV?)/T$_F5mdZEL9p`crL@oAK34Gd`L7,^bne+9aA3hle8:G-;G3658cP/'+VWTZ="E4X)d0G3O_^S#`YRYLQpm+dl"B8q>F^2IC>._]=.X'Zb78e8ZU,!=mXG`c!`Hj!'0)42RoZFuPAAo4c0Fq=7fFniT7#lm(Bb-[%Or9SiFJNRJ9n24Or=CJ]qt5pNO(,TIp]dRsH`\,44<LG,iE_VpuV73;r6U:Y6*[cI4iBXDoeu,MWm`#W4(u+'%k2nl?FZ[H(X9rWJ-lY,C\Tq5;#_*>4g%SJS+Elst;+Q"t#cKkim5G4V8"[8AJ]),qbV5$s<gVPp(MpGK#-^=\H[adb`BFMLXmAm52DC)UIDArheg94c2DW6O3@)@8Lq-WBI-4$CV_eUnuAod!1o12%.dE;>W_K2S-A6&)^W1aL(*L<6NbPjHc&i/dM[G*:a90a`k>]G70p5H4r;Y&lD9V\5:(AGe)7b%*:G['Z;2<[+>.>$@;*LJ]L\lGT.UZ.gPVM-IG0DR%T:d'l=N7[`"!;99fYP>@Pr=ZhQ\Kf_6uGs3VA.9%MOSki`.YV74\>N%tZ!7Pd[20YM6gFH[`21N&0#a\1'3'/WK*^<qd\rBVPe*Ln^sl.7:+*:;Vq$BA7'6]]+JY3j._7W10+[FF(;X$G.n&Ze#5&a$=aP%i*Ue,koNgWQDVDQ+13:`\*?R_goK/WA5P/Su'ZZV8`nchGf:6\iK$c(go7?c/UNm=+6RPb6,PRL<JsG,3Y)T1%uIC$9rSCK6'!D\p[1tkC8flM&/gDX[=]S:`YsAuaB+edQ/6SB(B0n$:qVP91[nVFnk9&G/U$'1,"o:U@FP"*7u#?\cVH]OJ_r+r;Rm^n5pK='rJ"cm%oD\jSLKA77QCtt4qe93;QMkNNoJg5b+<ccbQI55M)2pH6?,(5B3>-HC#<[`Fb*-nHD$KFU6WM]X1;^f]UMTEF/cV(I=mjWGBZ=WnAQ!M'dlr3CWHKbqHb"D`W9:%CNL+7ntFdt(hnE1TX$2=f\"X0q;e<J$jOjfUjNP>N]b@2fZu;ul9:(`_5?G43?s^t.aGrY#&e-)eZjlIsJS'aXJS$WbIghHEe*V8/U\'kf$MP$`Ua6)a0"14r0W="7b&$3TQqjLWP%T2,d968T\VlO5t^%jI+AbG;68Ydq2n9K4iem_lrIrDPVm+"A+e:1GjuJBk@O/;FidX]DR)"2<"VCR0Cib*mF(I&]\[&?PM)Y5u(E@6Ksn?=TcEU=&$t,Jp]IV7U4R(?g$`)#OLq`Q*2mC#FTNsgCYuTLS+.U.r363FSe(!AaRY#p2GO)Mt(K!IVqm]7R/$+VSE9!S2#8G4;eDXLkjQc@JibT9;SG3s10"=G]Sn.'GE^=B5`&d)uYY8YXHbn?f]skIZ"T[=P>5o"IdP41o@2>$>U6*CkBVAk=EY!?XQi6./:.4iis7_c#o=;sIb)1i<&20t'2to,/1[nnTE)VEp1dCgEWV)*Lu%N7e54)%RbIa/oV\WT+-@7lcc/Y)O<s@5No,*Np;Pe[MP+p.te`AD'p^#"-IF/45[X/8H[PAD.13#qO/dUDHG`\&NPN2VnWTNPO/ip4#Yc:^HBa`g+a/VrTSl3A7a$O*!P^;Gqn?sP57b/AIM=`1r+h]'_02W<Nu(U_]^hMh>"=Ygd>*/EfXUuguSfQbmG<&5p9I)G2gC)3/qURnj1<*^Reb/,S',DFV%ksOHLD+h)X63#k<40<%4GNLjeUVf`+bXeZL#RZh,i--FQ(i.:E7um:;[Ykp5FjDfBAn%EDM)2tsm4H;h&V"+3gtdobmATtYd(O:3][pna:_d!'/roOWl1(u'uh4]8u9Co1k2O(PN"n:_GE3%:A/\A(\?>`%4)('-s>!Psr;&nW9kF49!/et4CH]<-0K!b+=@huDo3qmTQk^VWU!6lUXud39,@?S`b:ZEcJ@YR:k[ZVa0`\6O(e-+`pK^\ZB]J/1/F<$@rd+F:4%ch)ui.>dQGe#Q53dHj]q9$\r=M>@S#dLAH4!/[4<ieUQ6W@rRf3T%,lO$GMH]"UKc@MGr!N8#m[O7V%abLO`Mf6D*9)dK!TB=W[ATbTg!FPX:_4ZF,Xl@]`D=&I!=Ji4<$7'lS@.ncta"7E2.QE'X';rfO5:+MKi.Rd\HVO[e@LMqn",@RI0-n8Hf!b^Kgbm]cuQk\.EV^L?"<.I8T\#i#<XD8'h3k,=ckhAG!J=eL"N>M@Z_<Q(^(":UZ<$SY3(P7hJ^\!)h%CY'RcU2=?P+Z&nBe@cR&V4&8V-ZC8fn)X8qFL$7.)15KrXnVlS`58]c_RDIK-dIBa+&AKEE;g?SM/)p"a&:W!ULEUe!5NdfBa%oU4L0fQHpk^]i^"L%NbF`n26Y3A#$P[#:nqTcU+g>6E"OXeI=sWac(mO6PCs)tKU;TC@DpucK+"i50tT\D.RrL./[PoBQU&Ycn62g0hE%g,&9;MEZmj-'mp5i`c],Z:aJ:Lgta:;$OU!>T5"e,ep8:.562a*/PD'Eq-;?R5Vn-U^;@Xr6Ve3Z'V_*K7W8\bUm1\K.1H*#d\9.DQ4,8"kP'LZiW_;1-uq("e0fgFObm5D#N2`M+BS*el10E,i[bU#B_+QHOmFC>AE(.RDo/<D0.E_+(9b)P=iU5&Spi5VGJOZYRqHPS9B&AJ!9@>Ec-]E@5/5K)?)qo=-h`3aOpSdV<F)Og,Z][QMcb*bBhdF!';3"d"WHd,QXqJN*4_sKd(B*!rqL8C?:=X"Wg/o[ohZlXOh7*8OaYc*euAH!7:;@SPmj_#M=qsNJc[3dgN^>HVdD8PL*rc(SH5oj1n3CbJm$1`HmforFKoS"TghR5WD($@U1]:l"4+Q\0i6mf6>q"h9b;bd7A"WR>u8N<&5]qN!_7fEB"JHB4Zu<dTOD&'.@Zc(1PK0[hm'#IjR0jqVZ6*!ikpaGhm^)gp%!DdS'h"S#6\tjbV1bVm*XE;T$lc]KAX7Z@;g4PeSSu#JDI,RR"4^`tXp9ckp5D_q>Q]9[>1tqB>hpJ4>6tUJKFs0oWWG74H-X#giaQ35ZUI4Z7PVphO?"?l:VSORlQKgP'*<k/C(!/R8APs\F*bdL,CN?Nqk:4pWjJYRQ_LAprn`YPlQqE)^6AeOD@W>N<S4&XS'pD%D#]P!#+,_u-@N>G1;uQf,G)[``d.N?3^kuG`[i6qidl?Tk>LOMU)M8X[/"[FbJij6>M$Y)-_gi^/7:)!*ukLL=TlUC`c)2GiA;Uf8b$r.r_[g1,IsNO(q16S;W-iR%(FB==N-N=[Wm)+&=Aj`OZ/C\Q,t^58'OAPJ-Ir&B/<+ZDmg2^A@']#CU$ah^)ACsenkJY9C6?`_"O,N]CBtl.UE8K_jp^5e`6EjIcc4+Om'rgR:YfP-5&kb`]a,Dn)@GSe]u")NrQ0n.75>mMaH+JFaH3E*P#m[`Xe?NDM\3bQsF\K92O&"9kHALk,_If-)BFF/RJ0@M*j5@"@QLka&W>WGm'Z6R%EYL(bT.JPes%#'1VUZ"CICIKRMuD]6STc/bj[lmrQrL_iKj-^NT6G+D\PH$ue<XtHqR*,.-kA>('2;0(\/."V>sAVqn:Ei)7%<TktKI+0IGu`<Pd6nW&R:$t7?2kOIU+9.dXEZ7")6a;Vjo/m;^I/M9i"L%)WhAVFNLOO'XWrB;5r-Dl=P6`Z$@[oIoshPY/Yu\J>M:*VB#8N>L9.i2Eg^>V(kN6l/N6gQEYPV].G\C8i!uYQ4#h.KU[ZA\1GX[>9]=fd,#eCb3T=Z1nfUC\3H"qJbLBp24*m\V7"Q*.limdrDrt3ZkqM$05JokE98>iRO!_QM\$T$W.DXjdJE.Gm0W9e#68bUOKBo<u]G3f_*OWgq':D/qI7ij53(gH<5gP6]&'/6.d\HJMZ`t;Cb=I,U^$l-stdg/'r'I'5/4&e_WkVY!PX+9)E`(iW148&;*_0,]eaX>ZG5#]7"0Vh+Pu-IoGK6dGH&*juhm8/0)X<B^attl%k[]6I3=3N(BeD/&FLNU$.'Jg3uN9M*S9!4[PZTO58bAGK,RnAqg5$Y$Zm_-\d.1EdA]bTX>1s=:3H6j=)%i_JcF]+C>Sj#SR(q;NKA2XR2^aGbs58g4'Oc_Ns#u..=Ca^DheK1VpX36[B('TfCfq?B,XGC,^W>Fca71l1bQ/hG"7^(*2>"31KJC+T<p4aFYZ<38=l\H*(;4ou,I`#QAAn,p!Zgdu$.H+h5gejNi=6EB!+Ga)3O/msI46i/\4p@L`i)n(K5iJ_D1#i'60e/O$3'0@&/CnrY")4A/IA#T=g;(gI8n3Im7i!Y06uub)ei7eGsPJ7_9=^I3-ktgWD]fDV4mGp+nL.T1Jua3n;Ge8"1q:q8p;HEmG";7\SIrZK4GtjqC+76dc=`K@F-j^lbh'_h(7_n-]46*9BGr@(%RH&e@&k$YLBpQ"_Z.OqfK(RDCSm=`,I"gE[Ff-<X^i_dZLu=MXuA'b)(gofrNKHcipuhelKBsuoe5MYoc:'i!pGR>^]pL!H<5G4\&Sp=bE_7`]!Yolpem<e%Q31sV!2A1WhsAInP?XfR#M&kH<WG_5>?b7^*jMi3nuq?7]IQ1EVkP@Lr3q8^"0jr]e9[V'r*pKCm!`'n,Wn,WnVu%,mYdk-&M48>7Tp!VG(phY1I'4S=+I7*o.d9mdp/t/dM8MNiFl.DShsL"kG%-Fk0^alKILA4r6=.%mQ%dO1qLd]t0Vrkau8(7j2eGV=gn]u'DG2WQY:=4^\NE96)8t%rd[q>BPq]57gQsHa*klei`pL:!HI6`38.CqS=3t]'np[]e^_"K=J5k!(?s3H88ocl*&Dmb:;:9;f7-`DLBmLiJq!H[GGddcRs$\QpfkYPS&0;5)rlhG>2eq87[EX55*8Z>p"!KA>,["mF1'q>bc]OE6EFF1F*MpYLpjRgZW4*gL(]Rqi!0.[rC\lR+HoL<Z/%,CFK=#*m9?:E^UBnA+Li%DD8d?o&DSQrR481=W)K4a4XU^BM<*GLKfVhW-37lFSi?]g.FE;3WcD=<P0Kqd<aAZSNes\&_L&J8da,NO3PatoTQKDUS4``W&%QW3[#$]>EE`uu9>"CYi]CP^X,o`oTd6Ek9Q::IGh"#j_"?3e=<4ld]Qb]P5o#4KIrXM:u:As[=9YIck#]>f-2V'&/2qk)n!TJopMFA),`O)r(t5)[A;GROnunMA(EOZ+,$:"=!-Vf%53ku.P.Q%;p)"25a^4X02AR\#ct[qRl*n/Vjg*XR:1VL6Pom44DpTm5#AA`SdZHQ?S@TBaEi5R;r'"3DJbg(0T7.k6;X8;eH?FMptkD=Zq61X8*(nUm8&,RU4u!W?pg':oJ2P3V\Nho4hLGmle(c";3R?Y0!<GkK[/.6\RR.F6g^JEm3$/"r0OhQ/Io>"AHkIehU+N-J#riUY*b1.S.3$5]J[ZosUNbSu6SCG_1C)&:oSep64a!`b!"]Bnd\nq]qh9HPOH][f,<p(ZQM*RnOjhlo>tsQGol\:</k&le>=D3;@t,\thHVFY%aUFP\D<ub1Kdp>.BR@:MD!))G-7p5u_,Bl,mBR:Ff+#,c,d(3V;jDt.+]?NQcT/j7aMhH[/JUo-B2CDTiIOKN+$rhGtE2tV-Em-'nSJN(?.gX/m%><$8<sMgP0)>H[?7pJ5g6*r,9-=]+q/%li*3C^2\"F;2k6fKe``!-l+ZS4+F[MM7.\hG4Wj9maR@@P8O;s%+?CX$5".t^-&G+D\c/"I];B,S'*+m,Lasn`ROWK$Q?N35-E:Bl^u$3E_a@pN>+BIc)L^GI",H&rtfXXQS#QLAG6Ro5I`%0.2kiC+)2PX<s#jt`_0:@6GX-9dW+kMpnmSD-abse^Eqa;>JH-#4kNUjubUb<M$&BA4MNP)W?'H'8QF,mAr5C%t;8e`njWh3oG\O8MjgC''/ZXsPi_(V"eX"mD;Kj3H3B`(p#G=,Uj"kHm2K%>`&s5MjMkT+u;4_r-84`"=hcQ:$@.O*;_Kl"`nUH(LsB=nQY26*r'_#11p@D;k1tWUu.qN\,Zc0qpJ?`GmY_LZn0\IdCAiY43*D^368N#7K7RUJ,7!+jnFWi;c#(7nt8nT46A+@.CL<TrOu0tC$T9j=X9):-J_65MU+`sSBEnpFQWC'e2iu+^*'cW9J=q>p\jTA.r3:0?uFj\!8p/D^o[f[VQWdHDqZ.bDR?*t*OG<&,rRlRM!)>nZPP#85(I?EKqV9`@eh*Y:bu1FhXgC?f*lLl<m/gOP*fE5tRU><Z-=5*Z:b&0;88AVPDp<M'/$'OYgGr_\m-$C^1Kpe`fnM(/]s<c!ka]!>'H1>i>D%EE("'^#LWN)N$,uTHl^"@kDM?W\!<N!be`O\(m-P'c=%Qq`.5+bf*4ues;\mIsRJLr$E4$X#q##(fZO0b,X"#UJ:AD^(:Q'=Wm<(E<^gVBF\fY"SA4YT\g#Vg;WY'lP;kf9?`!cqehT0)Z8D_e6RDDhP22J(RDV8A8W]*S<DPlP?.G2<%7"4X\@:B?uS;pfj1KGc@=oXUR3,"%#/JgQ=`"Es="1[0Qh$PuWRHtYh%b:aFOA8tZuJO@i;BhoL[Fo1l//HYFZ9W(E+A9Z1L*u'.UUZ^P[:/J;+pO9?>mXR"KnG"@T#/ED4Q)_idjS<"TDT_5JYL\ECJr[:.aX,nBW%<-><$YBALcasSqT3R*'?lH]_m4nWuGLMN-[>;uj`Oo)c3ZV\X=3LCD+-,B!!-nEYa=<Pbl)bTf1e:94.0j7aRu%^B<jPli,='mIST;h:X8:D!rKN@*MiP$E>CW>1*39LRZa[[5]LPJ88EU)WLX%T=Zm8S?>l#jK(<P67CiIcp^A!\XEL%D=niXS7^>a9;YWmi_Km2E;Q[hq4ojT5r1j"@KPbk>.*-k`%Rr[$Kpc<o/uW%<R]!#%Z_UK],goCt)HjH_6lL[KkLH&N8S0_IpjM5dlE!UB=U=%%84G,=FfAepV=e(]Aagf-rZ2jE#U/t-A7m\pN59t+(uXY`ifYloc3idmdt]LK@ObK$_!iW,D@dmiT.O3U!eOY`_LeP];9J>`.]r=tbk7b3/^m[5f<OX\,h[i/\>"!m(LDg^p3eYG$8f1uWWGVES3>*rr,t+RV?"Z-n<D49E8Em8c6(`'s48b3l!gs5m0o)J?F's!Pg9L!;=mJSA]5Bl,C7OHZ2d1NMj)"q<.$W1<M@LdsXKfWCVdE9\,S\!=`FEnT?-A0tLs7E]iOutfPel#H<*MLQ(r!lah%>PA&K)q]>E%>:tY9Rb2DAX8`'Gs3`VPff0hs=%gpao%m]Ku:iX+,=Y/*#UfuWL2sn;NKn%&kT#b",1^8>ttD&n_qLXNkXQBe5mci$W?QP"I-=m1,IQV?.n8Z`[H1e4(RVn(`7GV2.\20mbH*2]l7;99.TB:7+u\G`e@,V$9:I0io_3536j:IVD;j9m&>;>fG=WV-c_%`khX)X5RGcX*a$6H_E/GrUe,nk.;N&E"I0n\'uUc>'I856.D/'D;0:J&9)NlEN&e%b;1,1^]Bc_r1;WR.cB?I*Z1;WN`NfAZVIY0$]bb6#)kJc<2=/U>-u_H>7XKCV,889liqtQ;(./"J-VAsW8opaQ`>%FESH1au-e0"G3,=[McES'oiu^^*GAudeT1O#nMK3X+H(BogpU>s*L:`=q6$bj%le7EBp)V$PkjNrZJE9?)^PHk[f9\)?(3H)jqa\_85eu;0f-9`IA)+2nP@26TE_:nc:=3Vc:6n$!YRM_.4>o5ghU)UL>JQDdAdme=;R]u/F]<FitBTEucr1r!-`\lg'R6.D@2k3:G<PZde`Ebaa%R$dK^u^$N*00^&KrtogBE'ro9.a5MS/01Dm$0E-Q!1oWrLQPIn0?b\ib/pc^&B=kc5]1Up.E,2e.[=.)I:CtatUE7an0[Y&/0X5k<"FuP(eP4e%IsR,.-1(P+^+XLSB30!3R;niiRg1B-'4L2<WK]LomY]%5>X\p>fX'8W1M8%fC-GZ0YL*!",q+[=sV'e`FHF/2C.]:@@EQOjeq"1#PP(LNeo174>sd7?Ip<n1d30G3Vo4bgL&C]W?1[&Qq7c1H26(tnfc2&g&j/_Q'8qP*Od>l^?X;N84J/#=KEeg:3='TuuQm;l5>:@"WuClMBV&QjMp&bd3qA6uigl\+p66_$6N'b0>!V!<P[HH<lDp):jn]&=:O:`o]&A/Q<8+cq%,S%B;$Fci<MA5B;BK,Zi(A(sW5QQ-B5;0;C'd-$;>p"3g7bd<<>`X*2p8jB\R7_HaZ,,0PO"Bd"CJd$-B`5Gu?q,_9&Ur>T"\>G7<Dn@->HQOKCdJr1O`$fD*8K$3]%S+jGYGhuc9/oM3"2W@(Ac*BX6KtBitT<(DfQp[k^W8u'R2sW\/j^f1%G*:;#\"uDf=CS8He2<+6lO@u+rElehapTWcuhT<6)9R7LmrEEYQ;F.F>g@0Y[T"_%<m$Kj."3^M@(:"]cAOeI.^_!fW2r]^`9auHT,\U7`p0q><cF+^Oeq5bPjda5T"FA:l.$>PV@`N)+"dohiM"?q4cO5dR5B93WC4O\,;b9r'XDFMP'Wel')^W\c:F/V5!FgjcX_d%KWGldK8mqhUC?A-7g]^!5?M^@_,Pa=q-c._GXk=oO;GacM]37it:e`JPda9>e<;eok%EUnKM.8FWr;@o<i@4;U"/9,,fW0ad65Mf%e;0:j)C^%a<58SiCf[L&V4g#H5Pm_Xij\mj"`rBuO7V+Vb-XAd]uUt%6Vsso8=nRa[%8%(!`!:%rJ[U`Q7Db"**lL`*.CW!heeSF?L`jsOQglS*ml#b^/c%CBuCC0E8IbfPbu'h38[^]h;A/_cMqGWE?9,VY'Ami]?[89sY4@-77^/&W:j`KluG3/R+Gp!%O/@j@u*jA2,'1OdEOog<ZICsBf.o(r&YR_*="fRcfWrFRtuR<MjO\+Y,KfuenEe]/&9V9['VjP^X3+hpQlE7UB#2OaM]NID!lJO/f4L1+kCcLEEXrP$F\r4td=FCY/$!,D1Y:\4c&QNricP_feD>`cK#/Qspo,k("nHMZ(oU;>7u)HrZ<IDrNA^nud[$RsAP9#ja[G1m#r%6!+X0Tnid]p9+lk##rE@Z=2Cu3!q7Huh"A-G-8=7[tp\EME=p&q[.I@'KsrNO7Oib)aTa'6^ij4Z.+dG-[hXZpKALr/uC)Pe5M"Xt4Et3k6jLS07'E8'!^b#jM5drJ-Hi+&'BZ*#^)FWEW--839a\BRA13,$.$V&E0Hqp7IN89*i^*?b]SqsXR+E>WiPa74B4HW$oh!32bn%m9t]hR)PWH$ZinBaACg&lWYR=A;C2jk>1es*T/I5e,N<\]F^M=BNSYDma,jq6%\\Lh*8+od>,)mT5[6#,]QXPtKIWXV%75^]E#],:@i9)>hK;+Pk^r&Oq[E>&$P"e,<gIRa=Ys-7Af]7!(d^Wpc$tA\<.&;.6%N?#MALUH=lI-Vi8#0FN<GnN5^SU'd7^`l*jGj8r&h5sIVcrA)cE<3<K-Zro(L(9$O:i0dpqB%lf,d+V^ltUr3@i^4Hrplm3"Nj;WGu?rG7B*Tuq)lCLtM%nqBgq5f3:24rF$?d7$=A:M*.#0<o&,q6OPlAVB8+dotCJ^_(<9,]u6[@@mN(7I)o8Am!`Je+4q4B##WO>.I,i[g1h5U=>f+:=#snR\]IjuY"sFNp?97urhZ\>YE(IdfYg5lF\@5q.ooX4gi!`+\IR/A]K+H:Zl6pQ00<mj):[\<)7H#m79jhNer(Z%[hja`*Od&;r%(Ru_gCS-pE"]2GH4,N(">>TYm1qFtI1m8jfVgN=Ni1]bn]"VCCsDrs,3L$j4%`i:7eYqeu>T2$CrhL$sWDM64&P8'<^$$t1-$l8:u5b#AYmB0Ob74)$I1US>?&A0#c-6%\K0Et?"OR]Y:7@]$>h2m:jh#'&OX+o41B.jd,''X$:IHm$!?A*N&5l!'!,@Vn&rm3Y,7<1BeW3B_jo\Ai:K^(edq,nsP_05oDWm]@3&R^G>L@aC,a^Z*,s0]#(%b]TD3`JAFZOl\e4b:8CPP%fHMR)0,TT8$u73&pZ\Z]>V.<M)Jq*RB+JqsD#64o2J6oDfD(C&,JRaXaG;E"ZJtPQE4GcoMtS$W>fUlHpf-kW4^,_M+'neCD!l_3P]*Gk?kX\N,:X6HgoSg8WPY7LDgilc+edFs%`UBV'8u>7t/X3CP*+V_imeWK&5ELeTd:UBkae=B;mu*g=OI\(GKtDQUbB(d^oD_R&T(FIB$F](D"p%<2C?H>$5T89D&LXH6-/1E-;YteZ<_Vb]8C)+Hp\;aCEF7h0]/1%FQEH98I;'"p6G[U\<r;cMVWE`g-]TlIrf/Ba5u<^0gUrSFhp6.D4p\#jF6\cc'e0m_%P]3t8#elO^0-#':pNXELSG/CXE7XN0(@(Oe%$KgkioHX&JAs^K.>4)EJ!XHrMh[O-qOak9p6A]B=[4e[Zl266(DOCubT!N3p/m2*8epAt-"hYka9btEih7^\:9?P_Z,V/l6W43kD,/>_\MDrn_mMh-]LO<&`hi92[EB8eC\jh*)oc>A1]UFB%\NFKIDBM,?`5+Z;ZaQ4aqjbUg'[h.RkPWp[NN0C^;lRGZLI-WC*Kc8bq/Nd^N2C@hOb7/URR"Du:X@Q0=W%f_t@MH4%ro\\qPR&\nc2[3Wj=f99Gq,QZ"5\\O+\darI9`H#YgmEhY*gDB'Pm\KRl1$:oi`k;D<0X=qUh$,!ugAoI>ftj!Hi'9.XSBh-c[!KAmqlgK6!PjWj3#AOIda:-J`&j75%eR%KCZ"00Ae0ToQuUl[c4%8G(fRe>a]]/Sp\m<`nKQ2WK@V#J]8d??[q9Zr[uVR&+k\$X&0A6kN=#$!&"e7QH$"92Yj\qu#B'6tu/-+;p%4F*6eRGqW*Pbf9]--FC&7]cMsC4P0l@HVoY<GIBeQ'X8KM8-[QVX2?V<m.^0&9^No9:o!rtsn=%;-K(TNu!\";B;>[gWTg37g`6,c.C;i-?X8N@hd<1-&jo\fcOd3X^4)9$+P''6aF?\W<,QZ&Jg-Gk?7RigZ/MG5=L+`mO%DON9:[oRQ0gE+9UHfSq;UN>O-aA4fU;CGQkr7nZi[r9K77]\RM5"]d."<'Y])Bu9s05WU!oA<V[WRq*-)DBcO=,11\!WU:5I?rF\;WkE`hrp=HfH%)k<q<KO5c]N@Nd3m_5^#D09o4!hOZ9/I)6L3Fg5FZU[6.9nm&FO]$7e?8_&t2R2#8EGR(GK?aqd$O?fl;0]H57lADV>:k6TC\6:>1t5./p2`BANaP@ljR11MGtuU@STrX!GK-M]O!XfI;3BG]P;sa4$H&Y0D'IH>$ca;=`5t1/rTsB#>`)L5Ta==J*]/1*iVINi'.JDR]7TE(%g)r;WUIETbQNTV0H-V['rH'9.$DFKMrPG`nVW7/r51bGI4^`m&R]tVYT[Pehl,8TmBRJ2>_(9e[dmCj$+7."1DG@KUD,$j,0%SAZ%YPeC=IRtCD`B9"Yld:B2@;#BuG(hZ6L^+ASGt_[a>E3&V9$SJ;dH;9)(HLnZ:=H^Q(&-j\g@4p`8i2*/D%7q+L=`9h-+4DD1pCC<lrZ?U6LhZS66e&k*&TJ9^ANeJXQ`2ZrN_4PBoL3)]d&@,&!#mWDq8Tk0O.D(eJAn[.sd.>5/8^Z7aOm_p1un,hff"nY(J?dbM*$t2DEuCC?^V"MG'U$S)NF)P1+n^[RVJsabXYE*16hSRS92^(Y#IS!l0gnV"Z17o#D&n)jUq1%69X:l]/oZQ@39Mk.p";cW%0.\2#`8/a9GPMO:&<3B[)2fdW\43j"+MgBdoQ=3]'TR;n6fGK=8&$+Fkfa[r:@$,185M?4YtSdATl:m13)m\j7Q$M"u_,<_kBa`jpk6bgl2&9"rab1iM"YA@`Ep*o<^qdP%R=s]1t4upRZU]:;]/umZt%M*nY>8@0(Tr@8;Y)]SrBJda7TWeu&b./5qu[Q,gll1U9[4^Qj%8=?Hjg=F%Zehm7cLLo2d@)o`c6Nu^SESEHEa0YUr1E&,E)G,RCP7\!<rVQNYL't[=fgdZeoa-W7k6_KS6NOV2K'OluVm?Rp1)p7FqbhdABFW&bd1"jlgo3i2I>**:W^MDre[J;7a']tNE;JAM)!>J#$u)&i9`QI@n7Nk;CKpSh]p+..7gHg`-5o-Z0hi\2i3H^KZB!sY7KS]lmlFYUIG;qdADKGK+Nh`G4V!niF8IEWHLDcgomn7pk&$Vm$9u=h1eWT!-^WEKaji:"c-<]or1LNXtP>K2"ro,B)l&it1+[FT9SZ:.KO*Ps7"'=eP8+;ZWo$!>UOJ?5/%^:iH73B#((dBc?MZS/^He=9d@GdrNEE[6u]ul]Q,RVR,l=Z3\)D&_,UX8s^1WssC^.)Q0aHUb1c%Wso\DWQKO>7J;4#JE5,VRS4:SQt$%0s\;*^&jcqm5c$S6eJ@h!A3Qj+rZGKdhMU"BsL\$:Qe#&SCi*'7NmG@'#BY`A;N#O5t"`+5FjbDsrfU/95BJotj_+"%!2TM=t:'<OO_(:WhQ;+ggs:j^F8U8SQt!@pRhc3QX&fd;XP9O581^G/F"+P@aJ_7M@ek80u30Ab^?cN4rD6@)(q[(/YjMK8.e5a3t!rDa&(<Bs=j%4!8's>cVQp`rSfcEdXKLlmD$OV#_i47.Wup!ua,^kCje$Mu#@oiq?kIq!F%6.Hi"sO\u_.4^rl>0iJg)/`k9R4Oco#mr[d)GG8]Ra;,pD:)cusQB(7QqBkb5).F7_c)S6i-IT$kb5&S?H(<D#eSqRPW?h%2XYNggS6L_46_2N9DqA-D0c4RXDUBW9bd_YR!Qe!@6IKL07VLEcdnq-?2TGTHQaOZ]7CfEfKD)@'8B('QD^RMgKFKL2_&FNuEBT8o+=)sH>5,OU[Bm%_n`_l<gf"7LuK&jA0;&Wb9[P.nuSu8%2t=aAst[`H^TBU&%k,8A0oX9dSZRGhP.+q^e#8tX\m\ipCfoR>jHR>NpW(*_m<1WEJB)3N";="OS_6=924[?Y+6Hh[#<>b/S>+9["ZK^bN[+h.jYr-$tfs9^-n4Z-cG_:<Vq%0L;nddb@=6g]A;3:6aT=NfGfYQM1PSemPoj#&RpfcXL)8smH5fj=7lYdq[#-_B)O'ib(%!CUotd!F@[.\F`1k^I!h>e^Ws>M%]UQpDTlHj5`EnAa>TQ>gIW8`gs.oMoG@3BDi$7`NhbAUXR0XP!GQIc^/)$P!@ar<C]8@39#=[hpc1\ao.S!%))<d2k!VGrTiJp[4F\JgZ/n8T1c'7-Kl^Jh^@gg\>a\4IY\4uV3ZgHasCiS5$-\o>!!jGD`o&^Q?(e>RrJPet&oPqIQBN5)RGEN3V;NXtK;U_cp\]4?e]ht:7\G+opq'VruNp8XIpmb-@R[LEG8:O8U$^)XM:WP4)/?JW-(^g@&qr/l'PZIa'IK&"F<"TgO/**PJ9dRWqPZ0-;7Fq"[6+&\EZG5:AQ"hlP3iD\Q115]c[!:fKIn$&'cVh<XtuTh&Mf0CVV#$YtPW+UW^q=C:a.G!7Z>(fPt_fq9pgO5">QbML=IIk5:GK2?'q"Fjuhok&B+W6la0a.q;^H]d&RuP1e#!eOOP;%t4Xl(,iX9!MT#ct[fF8lF#"=H*T<`LXI8X</3#lu('RL%(G7:/ur,gZ8j48.0T7rUcuNKqi/C$#rW2Ae6pstK_jU)6F1#;u&GTPN_3?iqVnu?AjXuk-W#1eLRli@;/f_PFc08?uO=G32R5-LqJ_\t<n1Qd#PKH]5uO:?^]n!<W_W<`]pl;<&O2;6h)%]3q@At,-S0?7W)]>Jd]i#DQNHUf!n.q$RbA!*c3g$#>KaC^uspi^`=>p.@6RkeB7\NL0"7hlp=dKU57%j)tX4/o%HG/CXV6J6g(/",(q4PAS_Z<iC<j2=dmTF`_K7tdbEr)l<LiU-FAduhL<"\^Wck`ErOhIHnBLI%A/;+qo$#BK#IQ:`MD/!+po[V]\G-nsp9<s4`P</TMF/IQt0Q.@*RD>md<P;,$rT5IZ<8E,8F)t$k\Kor5JuamOYDNp%n.gRiu^_GV"RViC<F^?P0E.E#-'Eg/7TIsbGpnJ)<)aEB5P+?UiE>$*j8n#`fqMKta)V\^8V+ik!8Y-k`%/T;3g,l\):(/G]QV(c`7\>hE/OJ!HijrpIjEb7[$%J5f7Jd^[h1WYCS%RrjIo\'i;\5j7F86)pOY*^"VRCTpX^3SK+o:lPfIRrMn,:G>/t64Y3gRDE&8(9Cu1;mrD[a(Qnl=VP(c9>=q@g'N"0%Hj%a+0CujlgGH<IcXdXF&VE0VI8VYg"dm<i<T^Y2<K!3;7U`'m1FalM_B(2@#I5hbO2&u2q'rB(k8g+[b;;AdK3oH0$ccPru[pK`J\$-L'0ojt88&m8BnR&(h2!HH*pGiV;.Q<F*ZRYWc'>J//kmr$5X>:61"j/tdo.r>\W&!fCP(eV=2*h&Qs/:qkg\:?PL,3Xj_+2UO#2KglN-\45.#D&-or/2ufp9,XMk2IB,ogi-Q'6D'HH.5>G%'m4u_P3OTN<`:KCUQ#iZ06AZJR_hM(rQn]7oU@aL"u'$N5hPbB1qFWL;s@ddqJI+%_s-Sn>q13.*FHEtG)#LU/:)J8->=d8Mu=BEsUKg<I8dtPI!,G,X,=8^KakM^I;0@$[h/O^2l-(%:&_6$o$K<3^&.!F,,$mL6[7,"oWA.K5ubZ><=^I99)i.]mhoLSu8B&6\M4bIQR)L0i`F,9/ZZ4C:&>Uhd[m>'ot?4;'uUsQkUe/*,Yj=qg<7'TO![j/<`koV0TkhB=:D@VLodEL+rlWdR,FR@m^&mK/J%Y4aEC6[6e)L^>([n0O(pNWlK&\,[42cjs2+8h/4"QH?3?cnIE1+b^Al`ZoCN4Hqq.9I58,j`QuCi=KlAH'fd-IWR6h^rDEff;nX)14:C'GkZosYuLm2'AN<*>k5S4GRf_c?6A8<i18LscU?oMnkJXhWfs0Uq_nrO!0J:!O,@6"s6sI2;5'j6Qa"kDb!3J,_IfFa]"[q7UcDgh'c@(d:,N=d*C!3L,HgcpZ!1Wm<$jL)g++uco9,?'"r8no/X`n8GrI\P5&sWl/Q&Q/+r$FISE<jeG#7-H6UX0M8dEM9Etcg"KOBJ*a_.^[K"sE@oX7H`UVERGNWenIdr22WUp4C:P=R?A/KG`7Y"fk3307k!fSm`Aof;d9#`7S01s[nORLsf#UW-4]17@sY1qnXsVX]7%(g)Fb8c%s(!8V//h3$G6R,hsrVh):CBiq"0u47G-=D?P?;`>R'kALmAN1mVuh37bNtPRGE`!ME,mc1o^`ogaBS5%==@$\E#;%UmetX.\$,eGDW=@Q3"'tb@=fG.\^"!_uoX`kO)T\#!./C)TB6m:>c%,a&o8`sjHR/(!%L^/oL<Uk;aVm]+HRV,&:Zu!)1-9FFUOd7Ga8@2,`T*fj"t*,:K24Zo.N2C%XsQWpW'EKX<0>?DFJqr9;N&'77)FgflsB?:/1'q$c:HrON/m^IaOlIYY(ml0oXEWD>W;Eq;h-)NkAtD]+J<3^&V*ur@ISpcd6i%TY%@9EI%6#"5REIul_7/(H&<PL3kFLAUpI_aUQ[r11r][/AG6p**NTpmbW:UK<MZ#FWlON:4/)ggM^#ig<?uH@=qQt:Hnk@fH9%Wl.aB2Os23PJ4[)59+U8+\t8g@"Yb_fs^5[*c%8pTg6`*[)W59'3=2;V:Jgn[A`Th3pF5Ck-Gg.+JQAfl/V,g^('Kd7p=MEiKGQ\`:K#PnUf(@]$K+VBjLD/+&=j$1'<-]U:_A32IjEM_\]Ds/0`.-cld,rBBO<o9u&.5bL?@UX?IC4qA+!4_7t.QVFI<'%!^1BKo"rV9j-VQpFX@N/\A%GrXMXDUiQA$P\e(uCRP)FE8OW,>J,P`/:%HBu%$?t]k1cFh&3Ra>eJ\=te\_K!t'(G%UX02#HkSfuNPI\<(d9Q[tA`#n@,KO]?L"4mt3U'e0KgDk9nC@_?InO7]pE[G&\]u>/]Oeo<gN-i!i<#a/5p/pX"P*F,s6.'3&IgIZf%M036N%DLd;cA.h-bHI%=$>l<"kejMIjL)**utrIg#!_2N[#[,8@.Q]$t3jZX/jMb0k$>L2Zo'EFI._2D%q9fcK;;:M""OX0h#C+o(4[_;#>.\'X(&%q&e_G'6!!^"Xn:WnWSubZLh=+;,5ITHni5B=0[Mi"k`ig'SL?!Gi2H!fff!uIu[Z`9=aKJrrV0/@hau\DPJq3`=o>8]_@!.lAt,NtlhjPm4HG(Zm0SPuGjse.>]tQ;Sa@eHP;T0%5<2br@+i0Vf:YlCL)[WZ6[?ROK(BqpVitNY.H?:Im`XVXUENeLXc4,aJ<V9oFb;Gm&tAtto$,`*FOJ/(V>K$R#3X3Bnm62139-K-cnL)*3eotA!WL6sI=);I>A3b_oM"7^LHr0/`GO;o0EQB0+\\aDjLhQA^(U[4@sH$kJ(+!VhmQ9;m6Mm9TIFQa;Df[Q_0j5W2-H4$,i2XB,<m%85`/-\fAr]$5=of;MAGY%POQ)C;3,Yn15GP5k5uMhd=Mq7hap5WZF=5ZneFn+XT8g'9^t(HU\-1u)!ZqQ==;q!_=-aLCoH2Ff1*M3#^m2A6@[cHNf1M6>1i>p"sfN@6bE0r.:iq#i*bu%*-hlN^k'=Sq0qHGkKfSuAdX4l30d2=j&M9%3DTLrQIiF(tGAN5f],Kg=:Xgb;U2WQJUj?IoG[hP^ClNb6OSk2&F"Pf:slT0[ok_F7IoVk6"+f"HNK+;mAi'0cf]10LF-r1EkmkIcDCtt`_+2%&"cY-g&'racB,q\ZJVS.VA23Ff@(gpO=mTcp'tW@E]fG-"7Y#>Ml%p*hiI9#Q"%eTZZtX?jB7K\XcPnkif<p6geu]M6;tnt&HH1FeAY,E4!d$4rt"B7>.C[/s<AFRDlje+lT1F9W`Gt#.cFe*-r#t5*F->Q6<^22i<>XLe%3a]!U^b3'TNP7c:$Y1(>W_XnB6rs>R0HO_B6fF+,mDi1N.QTP54dK6#BLrd'"^.]"d^Aek!]==SfF[1u$h5uic.("nXK6IT2oWBG;W/_l6k>:.5l;KX#*\:ftgKa;]D:A'_2IZ%hX;FA83g5>A/aZ8u!HZuNL4`63-l!?O^r[*ocl/I:SXq'Yi>i)!p=d48#PTOV>iI.@.?QDZI73aQ[K.oidZ5kb&AN[UT9MW:+pVKWT:hECKKg^7=[S1]"GOJ4QlV.0g2glFs1n,eB7-,'IE:bc$4jnC/8KsaXqKJ(":`ID%(+RMQj"@,>Z"!F<4CL5nHt"0.RZb%SFO@kau;V8,Q@INmM6&X7"A;f_NhU"GI3<n^g6"@-+ptKcA&7Lg(oug)aF4fbA]Y]:FD&KVD`;^?=XG"<OjY%i*^tLgN2Gk3WIGmi7<l!\tg_lRcu]3B4B$SAlF7Y#THLd;gOi6WMMcj].p2$6J."C9Wr%,HT0%l#+K1R_+HtM@N0LHN&dlj[$Cknb0Z/A_SgJ(H*K8rb.iMd-Wg^Q0NS`lJDLQ?T+#Dia3;57%pqF;?;GP555V*]Thbt>)LuHEcS63\>89.Gb5G)i2+<Z'JU&&i@Ql1ABbMW@-W>DGrf7>A_Y#+kRjoOh?tb/EWcD%6P/[f=tB"Al.I%;4]7,S'Go;odq3Ts9-sNF0WComU(7<7kgcLJoc4M@6eY=r[R%7TY_3A'\%8D5g$\"Y)qXBgHAU-T)Xq-nS\IP%91)TghB^@W;ZS:a]FeAYNRp>:769S$-uk*ch>'SUeR5kOJjgl8PEp>?ta@DJrnr*._JQ_q&"e+/b.&a[U2])D0pk*#Y#89lkrHegL(_!O[J'FGW-)Fuin/'B*h$c6BjoP,*umREm,gH_JoesP?b0=;dHeibb%63aptl.U+'6D^@GJMBndN=l`Gk6*jJ2!B]%p;Q1>TR)&oO."p.Y-0XU`NBdBujBnY\d`"?3+$=Flq"TKSg!$Uu[T%#BoN0:8E"pMM'2]:<ibQfN5n0A!B2"<(l=lP;/76D'/SHJn"24Nrq??kVFcur`,4BG2bk0)5Z&5l5(RR]kHVJRLGmhfQ=3MKZ7O:>i$D^\i]>fF<MHiBc%J1a(>W*49EmT#!q!HH$@nN;1(gMNY/h6$\"is_@3LCmeaR5]m&o8;N;LY?i0eroO*'iBc82Dork/VRgi]eifaOtg[gl\CY_[eQnK*3eX2%j]t@)Bs)P`]EJB=]0_W0%qDS#+B0C.`URf5h!l\&h9Ef?M8<D9j^3,\=g1CAP+gG]n=]+>k4Z[B:^d(_J)6>tMk&_K8A1X?5rQ7-7B`l/8(f&^o"V:S8M`;A:)ZdA"tAJK2mqmh'Lo2%dAQDDpBE,9Aq9BUbl-:eV8!C5Z[N-gk?h"`.VcqT["X"$Z8o0]UQDI)8??C!CZH):FUatRhAS'QkM],Brre7Z2:\.3'P!B`^W=b\DarU8Ljt:V-3ge188V:=3.()fMVfm*S95P57k&@L=<scA1;ppnJj%tbZ`^AeE7.'B1/V_BV5nfu[s]%XMW8:EfSF%pV(5=Ee_;[Fu</j5iZ>$FnaA9"?i!O2)X1]l_+fH4,6_jCp"2cea3gp#7:mp]KQTPJZY$<,hd^VGOWbPa@B&&m'Kc"bF\#I8GuJUOk7pK>u0QUrNNQck5@/c]s6PkA0+gkfmOT0Z1?dp9n5oO`A8jRGF\cPJ3:(>X6'OrnNlf>q;`">@pG_Ze)+$X2E3En_9<MR6%N..5$VW<(R6d*ap]?'q&C8`A]GVIs:=q-8[]4#7oM5<rUjdDg?VS^NRb4&FE66o]S4UA,\HTgTl](<M!BLnJE9_+?+K2F:K#ih6lmONDt3j!4cUW@VXnK*c,C,]g;_RrrpFtP/OAbgNJjp"+T?8uke,g&PQ8g+g+j@ZI_=)n6I5=D@/@2*5aDgCo&@F6+4*"u6uQO@dUKP^gjCL&;=fKS;@$gf?HP_n1iBlhF4LBT(h0Pk$6%?TliMCcslpa#rjLna8qjG9eYd^R2ZAkj*I,eSr>!);*t]RV9I%.3IE$V".R]WOebY3B3T%9dQ_U=6Rh:=Iae/<m>u]b7:dq8Z*'Q>d5JD5DFVh\"ON^3&]YBiS.]i";'ZV[6qTMWGc\J"P*b#>^Yu])DsAhr@R06c=o&).!Cg:Bl"qCslD8MCl%7V^e%9_.428Fp1&SY)Z/MK+&@'sAF(3IG[gQM\C1OS(BL&[A(0eX2d&2[?0FkmP!T(uQogA><U%i=+@g%T%6+m2rmDt+Xo/<nNoYoeLR;IgEmm9645oaPuTu9K.kS4:5&-.&2VPT7A-`6CFS8#)TFpJI))f#&!kXJ+taUQm+GFN1U]famhtI%Rj;_'0ce\L>A9\U%[mK,-l<$9'jb^1>E"'<iHg5Z=8e597U([CJ47)_5_tQ,DCa6.gX:Q3]-bQ+%tNCgcb"6Y2^;E_HGJPSQp$8U`iEY0pMtI'2+Q`iZb(`alYR[D#)fTr5rF]PC$]uO279nS5+h/3b_)N81(D$i6&*D9(Q:Y,UA8*P4d=CX/b1?U4G;j8K.DOGi4",.QT,%Y;941WA1)68u'CeBd(&!jBM[bt!4n=AoKr[R<C_V'Hkr4lY)SQ<.b4;WE>+"$`f=7?Qr$,g-^KWasR]#bL?%LYpTe^@puB>^u75Q6bT9H*Sp#VK/,bl213kqOB*,NQpt@LNF8DJ2&.[WsP*M;4BWsJrTNV_`Fh`h%'j`8>ikNOjIj#A3o"7k>U"h"%*Z%a=iVb6PmF#=r=hCBut`NR<dt9<#<SdEYg]!`WQ>4ZWrO&L=U389&](X-3'tA-X:sML\@uW`fd.[p]-R^'fD7/S-tsB$Epe<MB6lXXLSJJhqB+tm9KH&8*_()A58a@:Ep9^/cr`5Pg3>!L4\4-C%I3\&PI?k9j00pKpk"lue5ppmp:cZ%S"%<h]CSMrri*";8VFPbl,)HSk9eHk%P8RI8P@5jW3cP,%hmMEUZ1cg+c]b_WWQHq(M!.YMI`!JISM2Z9&o)cspqg4UkUp,=4PqZ#O.jo8#@<@J4FGGt!EB$&,&dEb0\%<)>J=rRlujSOg=m69\ifZU968>)Ain+Q4*[!_5R"kWg.H)<D>3So"G=.\tVHs^!/9:U97NiUUZB2mg5hhHbC&ShpDGU6cP%\B*<;*.`?Bp9>rg+-ef+1rO8;>NJm1b2j:Qni;-_Di[jHO+<rpc49\lm%`a-`!PccX79CbOSsPU-#d7>.RcX*ucOQNaclNcGVBO1;Y_q;)lW-R&rS44n$9G.tb&TA=J:+%_p'(p%e*$MCP"Sln5-6[1YPXm-.4dCF*3MWLtO4K/!h&e@/+2mi^Lt;^2\Z.h;>XiItI]hL)^I.C6^)]FsmC(',2'+:+RM!d,/3(lTbD-g?1-;Wo:d<^2KbN$g"m/6.p;$ReMPC@6NJrP`1-u8[$b(W&./8'K9(qX;uZl'<G'h1$7db#DCeT<k\!D[Z>7W%2Vo`AE7rBHOSZ:\?<lD;K#5<6Afsk0[_WdVG=["-l;)f)IU(#,)l^B(N1C4*l-Z6>S\GGDd/FVYl@[%2od:_E8OI]KPVR_8(PWr.UiLqju$oN@S#mrsK01>KrY[0-aH(IO[]3I"O5#T8(9r&[GQ8og(p@*?'n`*k(O,C]#8cNqHSmrkEc!9,g:.iUF9F<41C(e74@PIiPVjM%9Yi]7rrB"uX-A"$gc`'p<r:6(1^V(I/S8*fb5Ze>PaJFmp2_,fiC"Hj5^"'8KZ]/B/erg/M9%(XVBD8bp.TSYZHcbu`]ubOiug<uOd>(>e/n(t@t;!7"&_')trKCMPe\M]7IU_5\tmbU;sOP9(cLjCkRG:UL3utJkSb$=`$Z"t9HQ9SIs7r95A;QFHl1oDUuu)@YD6I#CsNmMchi)']VJK:]YpP[eFj0m&"-<<tW=UsLXBI/oi&c>8Ji18>Tcm)eff&1.a8fO9#1!lK\;b%b?GiJ]QLi3JhYN-8D'*>gFWpI1=sEbmF;jm(dK"GFrIt*BCq+=lq"0_+(;[4>dY8Z.8[$o-pA#T2s7nR7qdek'H[Vuo-I2;(S9"Yq9#Mkb0q)aCkP/R<]`4F/"!QqP60MAq:RA,@ns#L41jt+`E*;[E0rRD;'!#una_tL.llK'U!%46hnmd:/[>-VQt\E&?8G/oj.[+dtN8>n5f$$UqXj@qlGRPr[UiV]pS#.o&l7k5q073j/`@4WbF$`_8[&5&G/a<T8I,_P2<tk)C5_7f,)VO-:B*rI`oc9AV!rPoU-'5V(]MRUrDoWb>6j2YXtZO(G$WTX6t_@)FP\SGG@f*ZYr762Vr<cTiU2*r>:N^OSAd^okR=(*25Sbg5IMrU$8kXDk]*rZ63V^NLGKf\43hpJ0PQINQZ93(%c]9%%CL=D713,[0lNDgP.kc2B#R(BMM`nAO.0,)_s#p2XF[ODeoq^sk3\3mmQ?;D)<MtJK]tE2`CJmQnrOI_sRjS!iK[cn,^tW[,D'Uut@U*t;EoMY+>PuX'r3q+LPRE-?oDeYu61()JCLoL/LF%jBGn6R[:j4quM)AH8f)B'WV[)#7QnoC1&!t/fN^DpRp"ge3C:]=RCd"M?Uh@jZ8,jF8ACXFKJg(S0^^gUu)%=r;i<+dCYBi*QT@p\A!:A[NOXM0XE35e^=@`l(I<f8YE1:t^qph&jA4a+R3Q-V1gW^1%,1('\pW5G0YMi=g"'CpX<O&*b;TAML2q9%[^h89Ei]3]^NNdl<B<h4aW\q#p11cKCdQ6UVeEDZe_7X$g_OWAkr62Gjg0pr/AnAV+qJXHLcTCS_c1%K\@+gi9%3l`Ii0b+0>Cnu0mu&'(TrIQ+3,jaV^podT;[V\,8BNdpA(*b[LZk;4T.Sii+)4=jcp:\YniImK1H@HKJS_/O4J;L.\]+sM38^:]Ik+,aVFmsd`I2ctpL%'in4`Zl&[f;[`+-1sQSt@qTlgpSoBc'I)7-Yo7gfb8('V(U+M.gTP5U*X)pr1Oj;fH@oT7XXH5W6+F31ObsjclF^C+(Ll%Hs@j=TeM`S,6Eip);$KOfq/df`==tfT0+rB<Bf>f)?,%[SBW<[R#E=uI35hNVdq;6U7IVdVc#5D7`%sG4#IL*]t6U,q@5oEn9RqcIJWpU7^TStUO-r<nq10_t(>NZX*,E=I^go-pfH@$*qBGg.T.Z?0L6=BP,)>nuVG8qHp49MHD/MDCn&It5]F@/HhoHN3*hhiet3&CKJY7:Xfk4<fMg@WIo`>J@$.l%[R'lRo4GE$.9a*=4)0P`@$Ecn=-:s3[Q$AoC&0m=PLASXS4HBX&l'Uuc16_6(crh?PFH8\,9W3ZaPhkNK2DUKVI?p8i8^<H+k<`hb6rFoRmZPJEf\[hp?9IR$AN..OEFd\EDeTYDa/+)^TW<\\66sqDF$+)rTfjH!d4cX`@Lj![jB:u.rb9efU\%;BA2+PI:UU[7JU^A<duX^Mro@k33KdbJ$$X1>j[D4D1#;14o9/UQb:QpJM$Jq`nrhS*3c4rI,Tl++jE!maI;&]L,Njt0\b>%fcfe.]8I/RM\N.;VAIBq,+dHQ!jQ*Cd+%8t3L^J4@F8ol[nAMP;B&I:C9YHHeT8qX!blg6qR:(P_g['o[]4"p"[21<)mn-85`c\9An<XP264q;cl;lkO/r&dd0CW7o`6L&,+km;E;gSF7C5FEQ-J@`R;%XEPC7Ub,>DQQ$cJFD8L$Z5ER+PJ,7XLRLm9B1,f\t54)Kk7=&Qei.t-B6So'?.WK.ODI9lr'8gME]=KVs&H_u>+ikX=rQ+gNp^RpQq]V\k/"@euFR)\S:SdPB(C$;NZCt!'G6^hT`D.=bYWAC3j!gPA/J.k88oG:It()M(cB-_d0$Rr4^#d5*,bf]:!QpmWo3W@c+&Zs'<F/[1S)!WkfLPA6FZ,0nJV01R[P8)W;'r>U"GU5YF<'H4IS3cr\dSd4\i5(+]NWl:s->k6/Jhe2-4g,+66c@oi8Dd@c<r'((Q5E#ESO8ZR>"8SQG,*ispIcOb3WsuI[ZRsGiP$)9i;,ZDnUOp\_Y01=b74&[AnAd<,IC*1bfGTYoB"ro/$9*AceO#clF.fr5B[;]afiM8$Me0,.pjP=b[tQf<5r^%p+[[4$`o)"h0U9PNk3u9h^jlXj^Po7F`k$u,bKZA6a[`^j`%(,L$`D^C0Yt.N0/Lmm6BGU86@qm<Y4r_n+l4/7GDFG='S%e^q._tXpL:j=f`li;_!2PhfhSmt@V9J!dPW!+u_bEr&o1;I_i;=3CVO>p4cc.pk#gO*2WRn#9[W+=UeQmWU9q#_\k,W`0'.k;<jV!)-ju!0Q;:(K3LoaP!1K&_XUW1Ka1R4G!fDEA"a#_7Z\"EMR\[*dcX'X,N8u[+J<O3olF7X7ZcLj\=I:orfP]8F70PURQ7s1+\X^rq]hW"1V/kf0.mE@j$+<ERbP;rgN#RDB(JcN2Sr]XB*g_DT31B5a$S/TGnrrUi0r,=q>lQWLjnZ%E1U[s.<h74\)-YA/KnSW.#$kL5+kD35J"F=]j<e4=Z"VpCRF-@=u:pj\,Nl%-7r8loi%o/b1)Ea5oV,fkS)!V!#PFgZdp??h`55JerY*5KPPW:SA4'7+!!9hgditQ=Qf?J%Am.6rL%i<fkep;jZ+8.oaJDe>%ZO]cQIOQISjZb1);i[/.\JUNF<SZnU8$!Sd-!iO9,&;c_:/ikjYW:c=M&n@KH&t1Up@[9P6Wp,(a$'<7E]kAgr$%BIYN<tU!<]>IV5@@R6=`a28@mZ+\$8r.*]>3Cf:OXUt%a+=dBl8Ch//Hf*-A)tKGhD\CBjlIja*S)bdL0fo/27FdVkV/[/`/A"q!%MdXL0>12g-qLAXE1?ETA?F8/7b!Dt<LsX.X*gCkQ3s/kniHMCUs",$Ik<<+)ajF*pAGe&gmf/=]G94pH2"VJE_.KH5=bVILB4IsEH;Hb1%bWlTdg925h"=oGLFhm-p4/F#<hY*f:luRg>U.[^5MkD0#Zp2m1"e_/+?RcV*1bKt\Y$X<:a-[:nX9+:40;?cLc=KmhB:,0;j(s0Q0'cu[X6RD,B&pb$;-dp2FU.L;;NBqN.fdh4?e!1j;AGh%@n2_8taqM/h*1cS^.]E^Q4`g1!8C<EpCKBN,:1r3>W5/@;gmKXMY;Rk4hRQ/"D7<5McAD8%')cPs?[-LCZ`JC.%82q9SF!=X];-pE&YXXF!H4<a/>Z2ZP%$B6P&$bFS(A\g>aLSZZ)Z1Bm-^WoGHr#"c+fqJ2M!#\@q9JA2%iPiSm<Y;rrI(Jp&f@YrP;0dum2*:YVM)uut2PACe&)CH"[Q_e]+.PfY:X0hsZ562:XGAgpDn5?U"&D)rWDA2*97PVRn*18gWWsLK#cirGQ(.J^5asW+5K]c;DC6fWTPC&"k+.s%P>S?BM6%$0rl/EF5O>ZFad1>8oo+mBVZBHR96uuB\+%Rc:#1YEdY;SO.UY)-$2Mo<N!ql@B/`m`Rj=h_kCVQu-bC%K<u?VFeOO7D-@/$r(GCa/cM=<3,Aq2\c$W+B$[[%C(*_-aHjMO=G^&]u[mLZ7GOHW1Qu,fpo&]jofb+P%7\ka/@+T>2DF8<5V6T2Hji1l=Db<T"L!8Wc4Lc0lmtuedt@.HC1Bfd/qC]ttK;s/Q!T9iC=!5l>"6sDua28?s_H7MpA[^IG!t_+/Hp,EOD.A0Bn0A9W\IIUUjY#LB6;X<O%oWR]80Tf`3Y/mK#5b/f:"^1iM.2n)MTj5Jok!I/D'nkYPtkc-[JRgL`/3L_*'pbtpCLRjA%No3WkOg2`ku8I\*30]gsA/:&>Mn:2:RG.bG+L6TXDB^+_-AV'.\`ge>+Eu#]DH>m;.b4f&=c\G8,t&)c@7Ru(Eu5.TMUq5#jWa-Id3(<1\t8Ve^1nW)]\[LD70ZI<mlHBN;+WfDr@eulTK89-2d.>ER<bW8>=g5fo/MO8l/*ur.BfSn.(\0Zb+h&%YUKt)5'3>];!jZ&:HSpqCJDV`SjH^)tFd:5b016k<n*9,WpMKoM[(PD!Fi"T=Le[Qf&q8qcb\o1>e:udT^15U>-ddis`,0U@CkX1BQkt'g+1fP30=:p+]P&P#MOSAd\?*<:o*+cb-L0#t:*@+hbYUpSaoa?)_>Glf*/TYP?X_O;jf(%%)DClEn@O].;XOOLERX0S+r)ge`rTGbSt!V%@j8E^u<FaJ8+Qp&k_m*i$m+f>,/L01fr\8ai0@KPTk(X:j4t'EKPrhMD]nM5B'_[$`B(P`&aZi-H*(Y9$T7joSGSrua\obU=copZV#9X[.9'dNj$u#<*5ME1[gJUa]_Hc760H"k*Lok2k]pN]DlWHeMd^9mp+tN?4rAl9O,M-<&9He#EJrta-Q^X-g:W!l)@LVm*H=Nra"Z>gCO=W4OLhEprNhi`n$c(X3lWct?6X748BWEo20U6B7\ts7kRlP,X+PL#*WGM3UFFmS$X5-a57"[mARZ82,hm#-8o^[jFLpHAVCR8]Nr$VLkuBV)d'.$KWlP$=7h_m`mreN0*Knji#,VnfU7n'NY(`U6cs>HjtTr0pb_2>o1X1@JbK^g8mM5F!(1E^DQBOmu3BIGFA?js?DFH!F?)%A^qfZ&$?sTrQ_:b\77WNJ;@3Mah2289lR$aQL9/@,p]L'mECT)fYZs-QHlV=nL"3iXW6NlDPOkbFDC.uTra>/=cL"/9AK"entpRt9LWT_+(m*WmeWZji8jQBA41k2/7J>W63h((>O>BLYZ$c<-ZZYHeM^kUED\JDFII/0m!"U6]^c)pmX&qp*IF%':pj+ls(+HAJbA8f.lk\GAE[V9AnKtD\Tm3`k`F6.^O6hO:KUee2T4@S\$OX$Rl#>EiCqRq=a!UoR&fM<Ql<@i7T`YcZ+jU&B1kUWEfT!f$t^>Mn&T+u2R@bl4Q/1_B8nHgT8L4DnWnW*>#pO>Zqp>"]/55_lnGr#CH`bWtD:']AHSgP2B9-D9Y@uHc/*"=EqA7ttf2s8@t)r4DWn@1[r#\T+$JsfSiT!6S*j#)pS]8m4gYRgrSpo7q*5@:UH?lTF8&$%h7UH@NI(*lqu&5ncMlk"qK'fci6#f=g\=)r-23WL8WbPB>9W4q<UC0='36B\RIseSM[F?tQ$.o&DPOH5m$i%`W#Wb2P1_&55%a@g9uFBlpp\Ljl08SecuL8&%GZr`V"o)6Mdgp\T?_#5:AZC:os#faT>qT9g*iR:Nb/-!DF=+W@-p=4Irkq7:7<u=Z3;-giIj;gaQ.jg4L.<fZ57^IAc8tW9EDg8^FKCP]a4H=2O(_Op>5@':3<Hhq+=iaDPORt/6B&^WcYi=;_@+#birPQJg)ZA'rI&+P.%gifN$3^,N5tbdU3K+K%hM1"]k;cFWR_H$4pFJV$9+`I!iI8ZUmW5?QDQAUnsG]jrC'#Zf1+*D/I?jt,Ji]h`LFDs-4:='IURif%_(0mWrlO#YW#C+b[8^aN\7S.A!'\fNeZ8rCd2RW7;!<DEb957Tck=;#+]WV%!MT4sI[L<r3)*3A(I)D!r%@@mq:$if4jU?YbPr[]j,Q,73ab"RJWe;cYj!kpa:Tqai_mK5hHM"")`FI$eVi=-b&k6R+[AUoS(pGgl>'mk1j(2/:pPU$EGWii.;n#q]NlB_#_Ndm_Z\gsh*.5(J*>Od!qcK'0cDB;2c$KR4?"4I"9=jG]op0NJ`\\WW/'3CY_J:_<SC2%_Wc@k#CBrd[lE68[$"!m<imsl0:0*f3H,&NfMEr&/bSg=84.8;q/ZiXU26>P-BBE3Vjaimtq<4Vo3RbsI2SJYPQErPk8^7L"HQ//<U)X`)^ngT)"2"P'"b:Dm-E38$-<kQA:P)ibFV3ligkj0LFM^ER`tL73`)/I>9a<_j:+NM>PJ>0b;H[IoaFjA<FHm-jA$:&C0LZsT5[a+G#_O:S,@cm5"!*@3#D=gqHc.cNIE"QI"3`=HEPq(<(=X#q-M'Dc;g5<G\L[1@2mZMbkTQh.n;fq$&P63\TgFuX5K2$`2%q\9(rXqFs6oaPm6oZeOaoO08uSmj#&HLjS@5VdZCqp1]B5b$dD3cfUaIHstko/^6P7hRTOY@UZAd"2?J>Tl@Zp<;E=agO:E)t:#CJso[MA78-e8Hn_,Q0+g^5>`n#kbCp8XD:j,V2ONTD=\$Dci@qZeT((-%b$hE^*_`JUq54Q,:s4#66Vo.V"Q.\q_Bd%Xq:(iJ/=?-sZ!Z5I2>RA;o]Ld`P99+1ej3eh"3i5\<sHfI5t!Q;>DL.eu9a+6gek:]7Q<Nd]QLF/RXj_1S@(;ha:J2;K2`*>HdrSLN#_.sgRq0=o\_'G8nDiL7qT9`;X&8@@>]j?rL60Ud'b2AWXsr:BUjFNUf"Dr7J'5LH_4I833,TJ$qK2DA<T0dr2Mr9!aYEihP5=f!Mq`D'[fP?Pt8;>d(OC+^P=$SA';_X'O_gR)u!LM^UOZe'EV/&`=a#nuH*\D?q>+?V./4]7NS[D?ocfrPjHqm')aZLk;Y\4.%+o"[f2:.rX0-j%DJfO^^d&ShL:W!n$+=3j=0;ZI-Ap)9Iib^pZ<BU.G9H1VEs.."\4@cC=nJMjY)X8l&=VC)1jOk?,8@bPi=.d3L358*6u-@$$MO*QO2j2B()<3:hX0KD/i>YN6rt">maek8g<HFu)>9!Vs*Jc-bMq!/P]UYkk0ta!O0uJ[55#KiYQ\m1i`/1lV.TYMF13cpE"oY]0q_,JMqZWDIP1_3Q>Ag4=J_u>!$U*0qS1!`!?^\;kaoE)g,,$UOpS[2b8Gk(L)i:ts1Q_c$F:J4>6trUij=u&3L[^/7q2VEHDNd>ia`IPT@.GeEXl^^[K:<sAcr[U/mO*&VF^\O;maA,kbt+0QKqM0`-'6'sKq8:*`8`s,-*)SSQQ/%K?3b!*,KOa.pMF/02%Bc/-]C"/HaAG_Vm6AuD.meEP`mN/_]:^D-nTE/EAb4fhGg(TStkqH`1gYAS0XWrlVs\*eGcdg7Gn5"BTd4XUL\tV>;)Ig624P<u/i0L#Hs$)P12Y2#\aCctk^Wr%IS]LKC\q8s/".SGQmeU.J_R@3Qjl$o%mOku>U-WY0I@6of=-po[@aRnoXJdV1A"C[``\9LABX9l&P+dJ0O'd[DK"'8)N\8',M\W0H*?%DNN+B>[h%WQtEfG^19L,o8n#=Gh'a&t=oe*!(:^uoXu]*S47.!%I@L(`=c=CZk<\'A=l$EeriVCY7!Sq_RrBbLMlLKUB%)9hA<K/ZO&63X2@[(Z:`4L5kd'%AMc2dQg&Y2O"g'62VWMZn'ETmBS39%`f(<*&U5$C78;.S4RqP<)+Q]5dMpU9>)??cD1-uYn!Qp"qEM>LAu(Z;bS5eO#,\BpE:=1-/m3h4X6r"03q_D25(%YsggpUH5D#tc@_og1t=^e,rN(#s2qQQet9@1O02"[;ST_*PCt"dJ++MoM<K1#UYS?;`PZqdDuGcbnl$U8422)GK7b8kgqDO7-)VTKSmfk;IK482O>lu<18'`[FC6Do<<I/9T:ace%[d=-',A*=jG6sRGA/'H'k@!+eUd1K<'06p$@m(SctO5>V]O;?)>VbIg+O4clM"=PM;%OiHMbS9b&*m]LSR!S7^*/34G+.gbC\dPapA6"-*=:]Ojf-f^QMg"IhQhs0,m8LX%"tp03>GBL+]$KgI`Y%eKea?W>K.t'0iM41B_HQXbag*W,h)n3Qt:t06Ul'dC<iSRg$$[^ZgR?XLm;IjRt`IF``bD<_A-&]i]`,^.]Eh*<#]\P@1k![9[+]Whc`eP8E9<_$Nr2Y0E_pDt:a(O['nG7u"nK]ZcMni2LRQY_rDK#=s&c`K<WUppO]Lc<G?qSUS!cRpI'gNX37Rqu^9fko#t>Wi^Me"5TpM/8>DW'Q_sHfU:G>_TDTNs9]_uL-d@qBr%_-V[IB0QPk4;."o)Q'&o37Yt*Zc$\O7gN#5o$('8`r.2^J!`f6C]=%*&dOtl`Cqfj:q\*\0kkbGKZp*3ELuAUG?'gWiS1+6AmcaIUP+(""JV1<0gTgWA]P7M['sZO&Q%07*4PPOIRu?8li\hS-kSARO2'7!OVg@it("`lqI*]EXn*;aF$2qL>4hqEhUQBZL@/L9Kd143eX729SSVFUT52Y!i;c7'l)s#$6.\")(u./`pe7B>Rm8GR]]WMF>,fcE#&!&)k)De@:3Rg9&`=Np=-ghi(rfuGUBnJO'G+TF6.m!mGh02';2,u[hoS8c5JR3`>MSt6qj7HW+J0KTBT8Koe[kQ4$9D*bQ@=E<O'c/ClAqFH\oEU-u]h(;rGu];(trQgW?)<#G=od_YAag:01;pR+1W-iRtuC-oLCeR,n6Q!S^a@lrHd"(@`0aKNMl#KH,o;)A_k3$1M0n**RN]D6mC4HNT*WW#qBKiEkD?=P*eaMB#<ZMgDjU<eE>Ya%,T;I6YIR8IRIR&!uo7*Vi!8`L@iV[o-oG*HeKhk]hC18G)OMm^h/>O&+Iou(fLFGT2jlUCTIQ33-Iju3HJC*YU$J$,KQ[n#S%XQKF]ouF3<TRjJLYF4JN+I)reUOZ0e3#;o)?g]9i9S_?4e(j)gV1"^P;7tWT<%UaK&4U&@CWPttW:risJWq6"RjK]oafiECM]ocp"MLA/L*L^Vi,o:VC8W3&s<A@Utj)N#<Zt1@Xt/<#ZBf@0`VW<C&T4deZh8Oar)p*OLka-N#o]#_+Vu[Q'L!*&HR)*Pi6D]E^\pP+B@O4NlT2VcAGeWUm%hil?WfgTAq@TA0RthCiD?;`5V)2GBnMD0]+9KSV5:EZE+^(0g6:r_\`+/&POF_WV(6!I/:V7tMo%ecW0P?-O6]pf@c]kbJ>,8"4A[f>/-D^(iaY"U&A'sFSdQW0l")0&sE?HFW3?s[O$/_f;fGHimP0?:i#%ZiBG5mb0Gg<D$2S-?NRS8B0I@bD-5Q/o\n,;p?8@i<6FLEuH<i&=R"75nE^lrcuX[@b+\4Yue$\jOf]GlIn/aW-)EGrr-(pA484P,[j&CNlTX\hm"">d@9M!dVBPNCpUTM5%d#h>sbqfjNs^kHhGn\OOGJo7KOgeBODto04lF=*3ZZmC#ea3NY?='GbGBJeEJDMF2`mD["lj`h^jL:muXe[$&1Ac)?/INBZHW+Ia*["PZ-4SToqb2'GWB#+hK[XJ,=<hZOIVjuMM8J]s_)@rcgB&U[Qk5Cu@_Ofa5LN!k14mi+DHlAB)`Z!/"=rqd4PAb<\lD.lUPL#IhPQMi$$tC=sLgW^`>aYNN#_O:*h9/9'uh=5P&;,B#!ti&s,>2!%%X1nq-OFH>CfD.m6kENIeXQR]MgZH]:b"<\r^<a:LJA"Jp*#>ZQ#]Z@-Ce][R/X`@"LJ-sJ\k\3=k+do5doM(-8*48_4qama]Xh92^B#f3Lgk>P31L."W6AC>"Pd[7,;#;m*99;nl$'Bb,J$-R(P+r7S=N^h>3@Sg!Sc"2NEJ>$R@l#3V(a:`M,`GOY]aAoRt3nrV(DDM4(oUE.`Y#TmZ5crDQ<r3()*E8[rHEX5q84R8p;K);4!esc.`EB5EcL@G':CSA\X>C]?q[qHobTQ:gH<VW9/ECdg/9-t&(6uc:8np]ACi93Q0"f,ZNHqZ]VOSAPJ7#L([0kXb$i<[4bqU%%G@BZ*>$,5o<OHdP$=6KS7Sk!M[?SUM5sc,#ck6S7-g0<FmUB-'4C:QtRIH@8P"'$ONJObnR00![Y#g.<Z`MsWA\%Il[]0p!"jq0h6PAL1XO;9eIX/e=U(Km*.en]]k"!U4)OLMk/\hgp4:,>nf`(A6NoBSFAtnTP%Y1@\:<9HSitK9d3$GWZo1#h`9'*-/<'M"rf6fE+Xnh&ohVU?Ai/*mo2Nl<hpf2b9XpR.@p_;Ef/8)ZYh>fmX"=5*d<,O<JRW.amc>0eE:MX7r1,1=<8.A'MnN`qZh.nCKPjHC+(W`uGtqU*)]mGZuE.AHL0D'cR?q[1=$1r>Mr8[#=7aa9=nb0)F9;gt!Kf%$u:$_K?#--6X/QpDqkB$ao1u_\cVnjelH"$6+]g+'A+k,p@V/kl;bH,%l4cG7jJd^$*eE-.i0n-Fnn!&.cbEa#nWf5Uh-OP9H9H")TLWaB8g,!ZoFVuep"4N32!%VG\L$EfKT>qJ?kJ:6er[CLM>/,egqT(Ks&R&V*DbVc+73;='DX/lFK$Kf8Qda^,65P$`a;tWeokF'QWYA@/%jp95C2#[C>Fj#rtlEXq\a*ls[&t.77:i]8i6Etq<_k3U#A)VYAP7IuPu07`+?V?F%T](C81M0!PB1N0<,3JF.KdiiQ3GDHkdTX+iVfHRd1S6=JYg>:'N"p2$n0cPi`-WF80NZdLEGnaJupk*-\B)63;O7IY[Du6r'nDb"kp/(DEcb;Cp5Z3&r[uc5!k1s84%-;?>[_8*54sN;Ip\@e,Js-"/j3QM:$uoSt<hlZ:LABRck[2E332Im#`&<bE"4EE`26TJQ3$GYZX(]YA!K-EX1VXhL*5r_R8GKkZR8,l[:L(b2WO,DI;t=7Pu5/r_$Nt24SleQ<HOd.JX_1QML_s_dH:%c%4L+EgD2_Q5.Ces5kD'+JLS\re.JV\QMlTBKVujCtRn5,oNsDAij/h7%_7C=K]6O]!Wh7/g\6*!VhL(19`>H@;pBL4^BnD!4%pcLprHPgXi=j(Th5AH_i7"!<p??'/eM(C?_ced01jP_N_7Wm]1aE!?STO2\c\hqY`A9rt+dC/ZMc6638q2>*&Is@D<*m@pttMAQ6Uuk?,ls:MCac'h7&[f?94%&_rStk"LY>l?/8^"rTX7a1[!0fS-.dIQi1f,UDBds2kKo/FHtQKoPY>+sN!4T?UH_uslV2^O1ldqFKSbp@R,qqKT[cr6;CZQ\\qU^ud;o@j_%@T7nFbo6D+@5#a<phA'G1sSL)5XW#PM!m=U2=7dJF38a/fiq%\,hLS1"@[>?U4Y@_Q@/P]CLV*\0c.oOq^,ck5ag\cWYU]`p0KQ,DI=GOq_j=Hp',+A`seQf$[WBqG",ge$\rR%<.[dItX2VU?!n`I>_ND:6YlASJ%kZ/Tg*!$;d7X=)_K-Kp9O&=R>B,t]k&5LXXpBX2#1WnidbMT@Sl3/+:>+PW:l/X0LTWn,!,A@>]4_#4%n)QU4*MI2E5i+Rr]aZDCJ^kd=2U(%0?3Rk('6Hc%s0ZpG]NL>8PCd05TWH-E"7468#K<Yj[`%PfB\`^i;9aV:]ck<A+3$b^l[:;DtZ#9*HDL]!c"CAt!5^'H5;&uD)E4`E/ML'J-=[RBP6bR6'\-F\GfT0([7F?<],]:^WV;%"rc"cr9=(ll"qu(*(E)Q[]^;93Pj4lAFQ1@F`r7GfI:=(dr2-t!h2KRZd,oS`&\3+$/l(,D3:D3It>L9W.!GQ@J5-%&r6(r"T`]H\qG&CAtlQK_f^NtcibH$kU]_E@&ebT22$E!BDZ:=3e`4q!rP&.\?X\oZNg0l*2U<kFk0\A%L2WARNa:#V[N'pfdno*0.t8LTZ`>g]\BU,]9$O'/.06g"aW<1GTZ_lci%2:qLS[4B9C,>fZ;=UH^<a30rK?/8^:fVj#phfnNcUgF)OXnf*L+!AE=MVak]lX4@<b4&X;J:SHPZE5OCGt-9Q8N_U0AG`;oHL,Pm!\oM<kkt.0ip\S<Bn0&+(K.QkAk:EB-a/@j[2l+cpWD>W,C<eV^LG!Wmhtff!edEm*&IImR+RWkAZ8Ku;m^f0%X=#^#],>8]5]Ag#P)'eP]JO7@R$'6OLnk$S$B:IT5[;/"$C\b^1;*klQR,51"qZ!I`1NN[@*OAkedk4OE4S$DohKajrAeUuaH_dIQ.[GkVlDh'8AgB8pg:$N:AP0n&Z\`$XlNBRI$0g^_iidFIS!VN,ZsmPGj"']Ssje;6<;4,g>Ao?d)Y@f$HVg;hu(cKI6m^(:E5,&o1)7;O.T15OF$(E[2TTn[<qISR-(`"*KX2qdI>ZbJFRD(jrpud1p83YF[SqBn>@HkFr2J5V*)R8/e`n_l^p+D_!uL:o%V.,<CWW7'JUNt*Ja:`)[6gR/o-VZd.G7aYLeB]P,#8a7AWZn7Qb:)0'ib]-3b1?F4Kj'%86V&\2l*1(^FkI>n-<e17$!n,A0C)\Q5!glaYf(1n6\jj-\_:0<3>#LX\ml^BHG/G'!6r%HmTQOq=:##s)Dk>0i2dO%N:I#[5k:?*MQc)fX0%?[7``+#hG$`.@c%=4M"d+l>cIK"0efJ`5!P!3MgccF[*_`U*2q?tj7=G&BULK!oq;n<['$IbNWHA`&lBP^o'Tj@8asi7RD^6gfeOM:-A?TP^^XT$hs<P'ii;cQCi'il96MP+RH@`"9$\_'N8_1PjP!D68^P^Y51E<mq0YL\H(%"e&nYWh.#*FK)%_f..C=NUm`N9^eb&[qtV=T@]a#D&CCd(6'mX3O^,-D/,1`:<59<[D9>81'`('uS`Uq3^ViJ_32gpq?#0hdaWVTdea/Q[)Xt"E5pu1X=7SB=rU`&tm&bZ)`10^FTSc"SVg3aX4T5*,u+A7LTBX7G]hL:iQ#Q<$=)]im+m_>[6!/QGB*3e*"e!gqQW4ZZai/XPos97GCR8W1Gf0E`]CB"o_GDZs'^"iDTljak`Hp#Qe3O7>h$PJ>l7EYt<\7ZP37"%nYH`.5%?_@.J?GM%T)tp1k0`9&0@)R;)TH;mD@AHZfFS0OG2-rjf"q5X$DTh^V*a'j\&AP[JiP2skN2I;NhJ35c#P'[HN:gc%^1BFRHRM\!F2Fg0F*/OQrah<`b]&$#]BG1E;T#6tT3LV9Pb?<SO0eO)SRZi%o*$.^--L/[^2imLTh"3;Rh&A7@.GX!DR\gSZpW/>bBn6u-*j'rr%%>4Q-W[@92F=Y22q=ujg#XSK]>+Hr^sWls3s)b?9mhNNinjDpRUH.?Ser1nmh.;G^h!l_Pp[%WCsTH4kfa$%K#;hAF[tU:&qodaHn+Qs+$?tYmd;*CV\4NSnLN&\1G22%OZ]s*u9ibA.jNmYn3'p(l=n.:o73$#rsrT?MM,UiW]8Y5P9"2+n_7uXk^K'ilu]+Xbg$@JFsZ!*Jc-b6QS.0U>:2e<msbIkX:A&4bsGT@1Gcf-VA#[,'g07u!.Hi-8@rW5(Ao1qrhCH&6_5Vr^WOYi81a8l']"S,dYnq,H^8$`u\lNd68p)iE.dnDbaoDThHf6qaEsiUk"`YfXTM>;e?Z7f!1/d).`N(N6r@Zs+.8jf0ml'-bkDP\6R$<6F\pLpfr[7]5WV8uj<J'^DHe\YmY_8t;]*d^g0$'sRsA(<CORS&d3P^6%0ul4XoPgS8`91L+SrdZ#3NG6D)MP+HMQcZbbQ(08F?l:<X<iVP2LcO[_UEk.=*]:5r4I)^0DH!p"fsT)R>mBN_lL+UB@Z<[gIjl_rK8-`S$Rg+S[;d)$bt0p*B,(Wg9eJLW4;\kS-+<"ZR]hdB4-UCrY@@H"FmI+E<f7HWTCKh%Rq1L#>q`3^F3&2%t%2KV>X)tj4mU5i#XLjIiK2qRUW"<j;D$`i]V_@:9C=Wu4Cbc3HSl%_5:4cgSaS5EZCc`dKahAXg'nJ5dSK;)8o'@g9dCFu;Mud2I_T1m*)S3O*3`mD(j\183Y[/]7$eVa#f"&=Z3d@TGs,fgDENA3OdJ./ki8D4Z!p](Q`\Us)0)ot)*ZWP!)@@e1ifG5H9k9Y.&5]'H<,)EJ@k6+!XeXKa!#Qu(:mhWo,2Q[^Nae%8p\5-I#r,`8_";]QNSVZd!M:9+X$.hFZaGTBsR-Ibp^kUTD[Z;pM&q$&bTI&kX.+t\W$@n618ufBs2*r\$Wb4<2Fc#)"N0FB7`L-*F4-O@3IV:]2<(ePfY&K/&f5+>0h"E*.cZ@at!50C'3T6O56)E3s,jP3\9i/7#']*00"Ih2D)b#:.l!L8:k-4ja7UfG-SC-hVMU9N4.mrg=_^V[GkKnS[1121mk-u=7_J,nr3[akaoUslFIaYj3M@Ot2A8<Q9V5RQd1OpT_6gG`d2/KA?$)f]g&_/9PUXdOfq_B.ASEkmVgMAC/qA0e4ZW_<aU'e\7"o)_eE^C$I69F.QNI,95/B`^0lk0_sCioO.CP);o1:Z]XjEr(3CI/:%b>LL,C)`/hcjWgt-=B/XjA(,>T0V8k8P(;MJiH$Udh!TqQ>GNtqo31-La/?<EJMh:Y$3+!<^$kFS=Ip-8odr[R0tW@*sG8V>51ED@c/<c]h;)nI2@fr;j^iP1T+r'TAn%bL+D&-aOmh*l$hIQ<[>=YNQXU2PIOTtLF:L@q,3I%+t"#eAgBPF6ef`hrAD-G3H."IncIuq;FsZpi$sR*>Z.n)-n47b:;[Xur6^4KjV\orjtQjpJpUHZF^QSGLA/Yq`j[[KHG.OtEW.N?JDfCkFG"B;`r5_<QNJ*ru6]<eafFn'Ed"Q#7;7#kmXZ.f>8Zh;WB![AbBV1/Dc^SHffkD(RFiYmPC`iE82lZ]-dOZ\MG$3)5K9/oWcZ+T@D]mNp-j"naU>i+H%Pq]05HsoTS%lt=%Z=P.anV2b*!g.nFa(gtbc3B\=,C;<[r;.EoH'i+m86Y!>RRCo\X%^MpMW+T.+GG=SH5[70FpYiW'-[I86Q'U]9<aI<\[Xdc6%/+G_;2^EM6Y"4D=fVKk(HG*#%Z^FY\pr$ba();.:Mb^V$hY$'<Q1keAg8bR?S$]I5X+1mNb/8L%9j5mr4Crt^U!\\mZC(hq*d(*^'&S?_&g2khS2&)V5ZL;q]BB^s!gWDP,_&"8ZQHb[j"Bh?RckGTY>#]s(HPuR?*_cCZJI(W(!_D?87ZXu.#%1@8Z7_6@^G1qd<UG*k0>/-RE_..Q-t=rc?:tpjA<_Y=nlR-5MuC?U,<!Yt",`bI&mXi2->),K\e(11sb#aH9\rL^5Dpoeb6l.!T9K[@65"J'V5)B3ZMFS7X_Tnh$@0o_'m;48,T84a"DL1U%'<051=Iq"Jm122A-X2/b7ot:3-pMa_fp1f<q<aIk[,V2+#W$_,<6K=#c!$U:'<8[)53%F/hDI?uQ$pe6SYfelk;I:cQ&TD230")<Au&U$kU$_:3tXB1-D*?9Dm98!WMCG;$:c3LoIZ-`,7)t*fSN'e_:Db$4t(O\qg_RkIrN&lLs#)`Thq=\=C=MD.U`fQ%TLo$ZMpfZ1K'&/L$j.FZ>"cZ^degF6S/$`bTGQ=794LJSTS$BX0Wo`!7q_MN3ASa`0E8h[ucIFU[]2K1mP0*/rYCfH-'EB]T)6cf^h1uZN!b[@:@=UkLB!5>&)/F1)-bL2$W=%L#6fXS^o=(5+0;bWK\^S,V<&2nJM\nm.!Ib!=j"OE<85euf>qJhARek,:i?L@4g3<-0&+VqdogCFNf^k-MMDP0*>5:Bg`9Eu.Ppb!NOuaj.HX=F#2+#F%Qn9c-2BfAaJHLd(t6U3ibjWS>&'$aBO`Zj5*Maa5j7PPY%'>QN3V:o\tQ^ksLTS`&@H7R:bAYX"2!Q7G4_:&PIL6BX"c'cZ3[CImp/9Z-NFYmu:m84A%1-m:NlmPd->d:@TT]=2Psc.CWjkS2KV^+t@B#;(uF<2hIEe']E'D.sk<1BXLi//hNcGQ0%Kk2;DRp]8*)>VjT]a@l5-<fk)m(En]:1_:=fi$cf69CJlR@i-giX`[0kj"f1Qn.s"<N2%03S^'9,I&BQ/L;d`G)7Yp9.7MW;Z]80@9ZV+3aB:+[ACjQG6VYZ'P!8e86]ooT#[#)1Lu7D;S8ZIcuE?;j3b*2_]Am(_p'rDYo$$lq*8m*>cf9?KAA<ePN1MHJg\(f];h)?-.m*nd/KS+mf6XAUUHeuUWf49?`6qr/@-RD;CG-q!NoS^ZLLbUY'5;aNc'";ZC@q51:eQ`^*$-kJ*Hq>P)%\YaTE:<h:aT3M47t5hPUt:)k0!UYals'%)qHdmMm,-Wrf:N(ZlcIf>\C&CsmN:NqlpY]YR7<i[a%6c'tMS&!*s%3"(Gn[.3u8P:WM.mgta:1_77/]C9mH[A"?+mb`b#iWKaUqX"o7T.dnoAcjnueoNIQ?_8!0QhZhai&1)]N)ZYmuo2UDg:5`f]Q@!&3qAT.Q,`I#-_N+<`5;D2\^hLCZJ"'!QC/G`U_"F4nVlc4j^7k:&O#]>U77WOXr_4XX(42M)Gi@0+TO7N&cKU\^f,MkK2WG)<tZRsg)3u&$@I?_=>%d!F%LZS^%4#1.nD,)"l#j?(4;+d4W33<U$:U,JRg(7Tn#.$r!oi=`i)/,@F>&SVZBegJE0RDa$A#)Wa4N^b\_W-)qD?s(@,a90C>%'b"<<GP+4KG'N^tgb^8QHjSeKJWK$q:Ws>'//-gS:*Wc2QQ:[>fF"R5d*"9J3KI7/E1[Lqg!KbkKqSVH(g";R-1p=d[]CUi#s1ul,GiEh_V0ZIUjCkOXDM=Wf49"CCSdOW?i-+k6s3BQSUkJjWt&15Pcs(l\jSj+9XI5*`$nE_uiW@19oIc@[72k8X>$WkXRP95UL75hru)[QqHbH/[_N"KCR$g2H5u'Z`EbT]mMFiYq*Cqj55!JX]2^keMu-bUmG].\t"ltV6"2.)r"j6qch8U74iJk8dJ+_OCR'!_?$^/j?=d,sSmi@76T0.ij9'W#,bDH%osp(:3oU)=(eLNDj<-m#+`,8(UE(jg:BF4cp,\Ome3.N+!a';2_bZ+_Us`u+08`<?Y8'k;1RJ3:.M)R!l,9p)]HQ^mq=?0%EJlF\_A`>X4X.ii&/+A\'KA-)Bl[qg`Bnh"cCa-K#3M>Oa@b2M=rn5@P5*6)S1i#U[-QN7G*k]/84WIY^MChCi@KU\%6-DEtUqX\mVT3d'>c7O]ZA8r/7U.\#MaB#qNH9`g(tBq:5l$Bkk80),uArG<;gHOI,l[^,TDq[Je*qO/HKhn$uR:]GJ'MjDhW]K585J+tqZFgUh"4%B4(V%`iW+!;Uj)3gZ:W(2Q14)<c5%+#lKZ:`]NWKBY#Pp[46u?FtQlnPdL@b0Ljn>guhL-sJf>C_nOj[dGPMZQpkmd73*QhY=>:4t1+G<In$i_D(S*R&[jDS;`2B]r^!"IF%cq`(.toEY8_\%56eDm`0]@t:jK5<lO@hMgUK;hl56*!-Z#RERLJCjK>N;3DJr@DSk%rL:K"VL6DS=6AErNtjJ!d;bhWFo8@lr<[!f^5s3`:C-Oh(#l'XUY($S;HIa'KtPQd*pf,2hfJt][oS?jqbNmdX0DuZ.k_3"jS?&E/1j`Ud<>F:CYpdt$m:;YeAQ<n+9jM.Mo@k<.!Q8"<p:PUL@Bi*DDM\WqJ/C8tG\dq#F">#to7BK)q.B1ticua)]:2BBF_du5cC!8;"$"c`"6<3T^@HN2nF=Njc@]i&r^Su$7V\IGhZ4gIRS-25r/s(it1[Ef7MJ#F.8dFm3iJ7q;8(TKt\,D+HGQ4"<.[bgj<7l1hmd8*T2l&Me4KW3a#>h"Pa,[;plq%[6&!l@DHn7(c8<qU[V.+(I'pI\&*,h>-Tb%gUT@5WZh"Rjf5$5J[+;%c(En"RQB0Dc73$-^>*6(jCHb`^8qEMb*KI]/L"XkhY4[]kF8f:V@rQnbe#PER5u<eV45LJKC4_k0D;fMVp:&Z[bu2*tSG)N(-#B]R2WF4it)?O%MrC*\.O#>V#&higrS8NUaTKKHGR=M-3U#=_UB<h#JL;,lqXnEWLEsY;\M^ZGo;^P@OI"53p-VHnIg4*(#lIrj%K2@g8Ib;ZfqNouFFSXnt!;t!&H"#U)I"Fom96J#g0QDpo_H@e;g_Z/]=4<4AiZ.NEggFTQ5@SJl9)k5CHoO1<4KfJcCtC+r:'Kd;8U1_0e3C_&is$.MTC[&D,n`4HUA)`\UK14SqD7f$H]#;Tq.$M^ds,VhlE9GTZBZ\l;0N2ri/iS'+4c\YH]ZPjprk3K@r<]4HK)u-GU;RHXB7B?RBSO5O<rlUBe,gS6aAOE(r/1L@]b/8/1i)>2=2(<n1@d!^429T/"(/m17Z6L+*Qm)A-8A=22i0$YO\c17-*r$`Udpck%Zitsu/pUb`B\`pNRVt<nFDSc64nQH!nd55_U[9FeDbAZcfu.dhI[J,gW4[SEFm\\s>-s8sUlb)AhIG0Cd>s6nk6_l.ONeB:U>Jobs]T:cCA@+J$U9;Ba0Fi>H<&[YQEqMq:P%Xmo(=b[,CoN*-Xe9bQ_=EdNQ<6H/<&J^)m`L+mFa95clO%j&+'f7K+e\T`.'^KH'*n+:2.j\cEZ$?S4-$?sR0SI!4qjN6i6^"!rEU5%bQ01@Q'?'cZt8hd3e:Q#O/CV+-(HVJ`t)o#nU%Bs4FZP.-ok9Wm47dtuXc;-_fnqb"/r+t*c5STO:!'fELl5G0mqQZpG033er_,t:1,Ksk65`Sp^FETJQS]YO>Z(F>L>k!H<]k!f?<b[1G9\Vqkn84K^Z_sKYY>a]@3s6bGPTJBnYZg`M%>3d)+]u!a)tH1:Caj1S'M<LPpVYFS55m'W7L><,cP#Opp]pp(d&h\L?%^T,B0%u?:eaCqFs=gU3\r*\1M6it[;?)'$;J8lSRP<c+C9Z'!LKm1Z59:,?fG+<)9Tkm2[shAU8SFqp$)a4GUmA#]:+)ejI@,YU*P8,^BX-_4fTFB%_$%*VV6ug\%dJ#KM.N5e,0.1#q4>LM,oI2k>Gr<#3J6Lg9f`NPiGnZCMqb`[.^fa&BQt\`jVMjAdpH3%kT/a>iq]rUCgl;8!B)lu1n&-/Y=&b4>.lDmPPA6M59X%3k<;YVSs"4k5bHO`0U]a=PO3KDaEaI&Q_kW]_ke2%-hIq;:h0J<]5rZdbf]n0,C6OtkD_GI='$nJQ6juGCG,/S0c,too*\j&"RQTN29CEXq]m"9)*8^,DSKqj_$'Tef4CF)EKMK@BkjV49ju^:WopGtBJM`S5e#J2S4uuFtEuV_g8nQ^u8b+'2>!Y4PYbjbe:DF6<j6b=QLG;39kA,%a,0+0k@-5Gqo!MFF*F0A3_.(7EA;-`XP4"k6O!oF4nPB#@X9T9"2U2#*!2Cfa5/3VNNu>r7@@In7BcU]G[HgUti#Olb=0+[Y]p^f>F$tg/)70pXY<j;l*SNERErb[(Uj5d0/E%DjiIg)-)mWE@%PJ2qe._9Esar&WR[R[_KR;Q6eOhpNM#f^fq&Ar=T0O@aJOmN'p]?\(DH"u`XNW)RMl)NZr6H^&lc?fu0\/=42L!idK-lP!>[O!\<"^;NJJ2sP87DAXR$_8N'dc/11j%&O'i=[BliB(p=i:RCNbXp#CbS09CX5.A"BEsVX1^;o)[i*E)FE?h3RHD<%Hn`r=i$1J2`0*Xa;VcE9)TokS7Lpqsu]E6kQhk\`Ea>X!dU"6_5@qa%GN+a9o1(XX!<I+\9Pn<ju=]@0;@ht2gkEfaq_GqoU736B4RCl')-XM+6kl[#e4<"`D+Ce_r.>P_kFUPoN=7#NH]U7]S1@Ou7UGsKb6C632L/ub_ob1EQcqEXG!m:"I32M4cBp"c:^[+leKQ`G7Xb9M<O^moqqohXAlula'>p[PZXG,Ea/\mkjWsQ&eFJ_UVGk#[['3K\<WmLT^4KkofYKV0D%`!pSINW1;Mmq,isi7[_p0LL.i"a%@RX#F73[<?+TfKo#haL9!R(2"EuNa&c+&&b!V#D&J*/-4Z?T;LH+3Bc\k@kqAg[&`.O`X>XDacE89]29.n"'2:WA-m`T>[M*GIfh5t3a>!3n3UoF(J5c5;rsCG1eR@4p9U):6"M]b]!#J=1,:K(CquAdgrk%Sfj,>9TQ3f]2GkQrPqZKA&1)Rq[OFQmu,>r9B5@og'=i^_+XdJZ!;g&P&sD12,.(u2&3)MH=4-7h8'I20T*PS#ooTVCsVEk&+je&(C6!OtbYQ6X_;7!=WG@pdNm5d)5860U!C_BFmAo\MT&oV3F+jihaIP-C;9C=:L2.iOcf&;LDA\DRI;&loua\0Lh,A5jVlueNbeB_C`Xu71OnMem^[,!MUK7B&JRkLh?Q9aRq3?I;0$`DA8k'OoN\SpBRa&UOYgk(9`si$`pj7K\0">^/cCMSLlA/8EgM!7U@C3WkZ"tq0C>o9np1er.IJ-Vf>4d/]B=UO1f,k5OO]2oqL.;RO:NEl4r.Th#cOI,OIH>7gmm&lY9\DautuO$19_fP/md_^b$p0g/:oo-#3frd9.:J3'D3L.Hc_S;rpbSn6An\-=9V`],iY!MH7qOBm74V^UDh<brH?fI]0N`bB-5im3.?)8q\3c$:Y=sg=SbZJm*8":d9eREkho#E[2%NOO=tJrB:m2,s>A1jPQ'Q*T5%jK[eNAHt7LmLn!,4P+!e[h3R1&#0M*[,:M2e[9gd)D(#"cG_A3&=kk![Oq!WJ8Kk2M0F(+UJ/\1DFm<?2OCOP62E%uG>(g95g$uk6`:jZ:LXXu4'PVs[(A1#q[/jE3jG<dMroh4;&ai<F/fEU#,j'Sg*oB\=H`.dN,<edKfN@`6EC1Qad4nksormU-6Eb?M<OOc(g_\;qEWBd9A2X0G>Vs)Ino3EcIm*X/n0nhhpZMX-`51HcJ1m^@C'mDiD(AU,*%7?:)b27;&H?Z1o.]Jj.T9@-'<]?GrO)gQAu$.!Vt-\bR5c@C'>F<*P!Pbi/>-l#37G]T!<m?,X7"RMfaeKNd&?GH(gm,4)X",37VMKQ$JT<ZTLj>+00W:5PiM)Lhpb,(Nbt"-Z*oO\B&m@aaq$s*m[i4Ue?3EBOj8]fSFZU^S>8,sV#GiI+)$9WE([n!ko:b2iN+;fc`Ha-T9joBhH)hA:pdOpLeMH(ll4N$;meY9gk.:aO&^H".@1#X<do#i&+l!r.Q5"c$7<p*Gabidm<_*%DXuD_)0pp;X7FFGA7aT'k;MY5H;?>]WRp3RB.,VN9J=tE7BNG,X*UI)0Xp+;[MitVLHni"SAqou+/NeY3B*tTtq%sch]8I%iPr&-SB&h&f@Fa('DL"&uQ*7eA)J=J<'_NsBrjX;,qs=h3=\(f.@gJk5#jZ!OKi3"UML<j=%PH[Bbb,h(m/1MMOtACr?!jWQFTD56Y>?&hh^ZXdK2t<A-BCNK.%RpcfBTk%AsuO_+Ib1AUD9lRFHs?bulAGM-JXV"7!2CgLU$-/N[h'f3.B*'2f5j@=]e/"[$I@U-o5b0q=(W`U9>2K-_`#ZN#:p/hq"eh0.PK<mlPa0auOM]d\@&mD85sQqqY\u@n7:[Z"G@XYcSqT2@:47F?TF13A#<,$*401i-<9TR5KHtjNM==tt:V/+G$7hkP"^44%1Hs99:q#":#3_#2,jK-4G<9_&('oC7nk82(QM+V7usJt7T5:nm%gle[r*4-O]>"V2YS)*8qio.8fR2D)h,D&0o(DgMC6+K[knZ.6V#jq;s-P\u6HVP%TtA,kV-<PT,qobKLG1+#:1$TC6aciQZ+3U=X%&a/J]8pk$PluZf&WHME^qte_f9@r-tgPsT:H1P'6Dg%]BiL(@0!on(e0fHN4:4?5[Q$_@eUul_XWB\hZU*FOkKRbhr+X(R@JXS8HC!8*hu;sBHJ>]#J%04SRKEjGSG*ZFt#5P[4f)["Cl:7V+`W#0Q.s;90LU]l#\/p0H7E"$.%N5V!=D,a_O<]h(R3FVQFo\IK@[\02HA1jf=77FGW!<agG$P16Hd1F<2m*M9i;T[41Z61;q=ko/)W6g3Cn\AO5T$L;Q%E@(pAW/242TLHdrd*]JS1jjoKZ`@JOJ&<I&bAY$lSh):3,ZGi&T1Jl&Qd'"NB`Qc=q_MGhA`Qb]>q#lr*2GN<M^$/\E1j[T50Zj_eCA*\tjQA6biqhkn9\2r$i5fBi2BnZ-#?ma('T`CgqaoL*4\S#-WP\.+TGV2e*lf.ON%jUG411>tD0J%TgcD32CA`S.pXXtjds.4u9;do5>I`iJ8XB,F5`l.Mr-J6H9u2?k0:rQBR+Dq7.;J8I$1%.M+&XP'04;]hr66j]m<,MsMV6\?>A(&qIS>WrR1iHrb@9$?(<g6@TXnL<3EJn!;8+LQ__!PsmV(6qi^BPVj2($KAcE)$C#IkI6PWU0<)96^3jGa&PS#c6B.4_$K/4$4u'5SZLYA1Af)E,TLNTk#U'0M/Z2;,>_#jF%jX-3`Bj<>*7EftBV#$2A:[]Y.s!Oh[tYaJsV5@cRcZW?'s*E1<5tButWf'kk'HoLW1IS:O8\PLS,>0_M37gM/:0/r;*`>Z%0?Wb/7Ir1beR=1Z7Rjd`b-tj4gRRWOjMnE3?#[2Do+8OhF,ZPYDZbF-$c.D"2*=,5Otd#u,^-2+r%nf$73./3ZqU#9tQBLXj^o]AXcREB?/NDMp7cLMd!-Umh^>_1]M&m!>B]=:KjAj:f&tZVmG*<Gb(:N>'Wnf%+F/'_CRBZD5=>"Camo-KAG8PP1(4.MGcJC(Z@d<B&n2OPNZPoLmrMYN=T&__IgX`3=e"V*$?R5Z[#=8m!qKUG`;ng@2u'2U^eU;p5jF"O%KGO<IKE#Pg1mi4!OtojM7'lY808;)Xtl/tJY!mW'j7P*Hq"lqn8^U6jWLh:N3Vbi'3Q>I['%OsYJ)?:M/Mt'[i+MU.<fI`IirSru#8JB(U.F+6]8-lDD_";#i`lTAp[fpr[F2sI[0pUN7aDc6_bT>W`&++O`2+FUPX1G]H;7RO&#*SW$Ht0%+*BZ+8$3)]5Xr$Wr2WF+[!kjQ:<o(9L`a7/3&2utr=/QuKu95p8IV]it2GHdbN:suFS$Rc"3cl=pMmVGnEZRHfc74&#ip):lVa,XDcr^kjj]P",Qk`\r)"iJBS$T`r]Uec!GV"'6CoL0ft5=d0S!GKkLp*,\%!/FNrHUBfN?rJrUABcd*081#rjVdX0cYrria:ZV"`C=VaVWoDLm]k*OCJMd=NkDc^JB#_lu:7_9'C$,[/n+\=D2CbOfo,;$fo>>0l!>O06Y99p.)k)[&%6f&b_\\2][9q3:(HUX*'sn6$>9=.:Pe)]leOTTcF!fVEB=;GXT]FgR3[GMBTP8\RH[]WHlaerke91MUWn72`i\s=Or1pls+e'W3k$og\+R_'&g0lrc+,`rGJQj%Aq/HUM^;1QGS9+lc5:b<aSjk<LjG=*/n)]]W#KH^?9?lbl16Oqf`U_eW%e:$jV&YiIC/CcY%IpZg0Q40qr]_qMWj]3<^njmb/BM)o.FGS/j-C4=uh0J+-l2"("qT3*'_q2D7`-M(hL4*^)O\q<j$k`C/,_\0Z0JZX3kIi!'PoC%3aAL>`B7m'c^>Xu`tqa0_UkNZ'c8H^[0V"e(o7<gPU+1Q>t=kVV*[H*ooVpI&r^-hGI@)YC6PF/O#?--(b+Jdnl?!o<SDa4Md,Ah_4dGb>%4jLgP$PuZHFPs_*bN_c(Uds^H^QFp/)>q^CG:JFT6't#qn*@-WFec:XjH*A)R'>*2HV_ZM*qH9jQ6&YCZ98uR\4@@jl(TMP,BnjYY;E$.qbI0Rm#st_KbCA<j9;08;Jci*b!_8VWkP8b`G62+Ib@2YSBJ#kE5a::%oXj%WP"AuWAOo,R_WOmAoHX4ou;$#;UON1G;8L/A)Y1KpX_0\CbR0O=gSZGR07[[+,7'VT5S:S=8MuP6)"ife/L\;`[G.j@BX?#.L4((e:W4lfF9Pk!@_n-;_2JY\1W+^O8FglQakoZ<m0)1;:NcSlS*JL/h#00I]t7u+_PaXQ<W!VW7d_6rj4Ui>.Gt!jP;!gMqk!lEj*.+AHse>0C]`[WHNcI64-2>k.FeF!nPpn<Qb0,T9p^l9/q4GeuqVlK['HZuQgI&I:A[6+Q'@ki$$)+;jUS"H47"Xuo#0oa``kp1k5ItR0_Zp)kLp]_R:_$8I4g9Y;3DeHR'7l0\e;sPMj)"(H[?#5Vbnd7$1JL9%Y73#"uG<_&``J,h9;i".%?4/[`h8R8T:1eF&6B;n10/cR+^oW!bBrk,Fa@=C!9gbKgBKbp0uC*W.h1_"X%jb9bmrI[][L9KM3oH[cL,@[;HICQQU6["<?R3Xdd</*QW/&GPSAng3FBO_&@?O&4QdGG-,.IC^6[h&XsJ<h`N/T'kf4jpulCh,p^4rA#f<*Vsc*O"Om%N=j\^a&^D$O#AaJhRHc^B!L$Eqm6E7Y@_"FU+cYH=6C=O,J&^7XCD7$ji<OT8rCn,1BWi;3n\sefffnq@ZZV2)7W.E`G,_/pX>X#KT8Q$>5L8`Z41k?mF^t)@"/'F+=bqIb%0X$D6SI5FK,-($^%(*6G7l>e:s@qAo^(1$;4o[(;;YY(!9dbXK*coUqWVO&W$:"2Jfk>mM_NaFT(\7UHi;\2[;.SRN35s:A`ML,e,U6[lUAII5Agn+&e<.d$feTe4$lI^'0Xdu2*n?Vl`eR&\K13WjZ!XGIrfQrIA,tn5G5?uiCZAX0el'H5=ZhT1`;IhRq@i3_-rTbgpQ:@3TO]/=IPr`hI[R#KT:bu!"\*""P02&6!#!)m2+d"a46_DmJR;6K"s!J=3=,XWpBgM/Emb(RlFLRZ$5Q:7,*(jDiZI&=Qh3T,,AM+$.:-e+G5qn5R4h.:Yop*U@NTDXH0#X=QEGpmCc5GdTodKQ8#ZGRHZaQf>V=tr^jNQ(ODSF:X.=/(4-X68m2WZ-Kpi\DJk?C/dLm_"*NH6.I#$6MPk55UHZI+(jG&`H+0+JSR%*TdhMs`S5GV1qlFEQk.Kc/iV#dS0nl0bdXOY[,+1'?[EtI`X"TeVlC+>09-kW!#19&gAl>#FD.j91e-_pJ<Zn#aK$Bt?G^G&#=jW[qR`)CH`0lcTO4[GL)IGBqqfT.4DlE%4V(F"k<=Lari&WWMIAmBiJ0ZNJe%mLAXTs4qrdH]r/XKlni/+Dhbn[M8L,Qp1g`UjU*Km+-=rUBDI564u2bBE5!;WNS"ASepGgg,Z@jK07<cMJpZq7apF]J5c)Q%]:<[Rj\<+-VWB*M$GST$FnS;gTmKQ_Ktd,icbRIaE"f+JAu&qgtmc-i!i#U0\Rj2.5lk\&kLtlI/o#l$m(U&@/Y:Q+5qc5mODF*%NYj"CfikMra%j=20#9Jn9!CcL&ggZ.(Aac?1toWQTR(3DfLS#8g%hP7>mD\C0,E.k2GZb+dVO>e&i\Q+<V]RX8ZgHEAUOSF1JW6T[;dIk6OKb-!N"h(C-45k@unRjZ\QT=Q[1?fYY8=VUY3Ed(8#HXs;/rDZ)(d11*IrIMOn2NL:H*sEGo`fD'+j)IfK/qJ%k%/!0=V=L7E*mret@G)<%=H=#FmctQ5Zd[9jk)';!T+?$'.9bh#?#5@[j=MD_*M^O[DJAI4-AU/;N=]JIu_Ek5E3F=4geoN2VtNoG9)*Oap8L!nQ^a^a.+[:A"q7#XiD&rBi3(\H7'1jhcS7H>]G.0/JL'BS)*SX;cLV&*d,Fk"(togRBm+r"c$G@<9/-T`ft/^N41k_%_1c"\F%S'-I$_,;?]fqUR8C/Q.cn9Rh%RY<X0+-r!9@WQ<c>g5oU8/uO40!Fp*&jr@H;qf[_V5)pgCd<*SWBkX3%1i&LD4Uth@b8X*6c!+*!p5UA^cSHubf2":X]iC(?#oRJ+'eECT$DDN+0KQOhHK4@e)t0i:E_-".m/IO,>U!Q4IHaiE71k>G654]jp8p[GX9AACoNLmRNTS1nj!M/tp-(\V9/u>BG).M$f$M\mc"g[,QCn(5GQ-Q:A\L>3#e:,g+D8*jJ;"Zb16+ahM[Hm;#Ij-#AqeVQ=NO=L9V/0(Hun/mQTr>tj28Bb4$Kr[)QQA,CX*mmaHY&OW;R1!AcJ8(cAX=g/J/L*$jEHAAN1.\88nN;32iHN3a.>mBV`.@QK0NO;UR.QF@R>%Or9u7>6$)(#U+u_bGEQ=OWLJ^YW4<,2JXN.YKF9/f@TT^hhtShshAm!]*OK5K=[T="1uiQ_4a<Uj*`h#?+QCA+qhH#5XU>UmtnWbiA)ppNrCGoVV[M'8Vl!t<0DG4?Mqrbm>Q9suS[jeNh3L$Ql"RM.A*<qmBD;CNQ#W#':2YWO]K=48,9t[4#<)`</!tAA,^XZPq:2-p[OWCTm[QC-0*D\[(!k+*I:RsK"g-LGu"QcMSN8_.#4$^L4+hBPkO1qU/3j@&HjS#m*<Io1Fe=<$SXh/fR[,=^bkb!N+Ao-j3RRSe1H?pa69saZ2O-\sG4>F5A"5gr9]s-<UUca>=r*kgW(9!N:9@g!-2FVD7Ru5_b1[j0Ok!YX1Fr4\ZfQ&Mf0R!,Z<hFX,Yr59'7?ue.R_ZOS3S;?SRq'5>ZJnl/jqKpRidb6R1XQ`'$jq-lhLG-D-k$*\OSU$hS$dAat>h:O>%`7HZg,CuVtGOqrinJe$+[,\.MF&IiN/4GO&a=UDL2]$ojWF$Z,JGM1Un\$`k\+IVDjgb5=_SqkG32TS%/`H"]n2a=MK7Be>]K`gX:^N];80,n(FljB-*l.Z^LUQpYom"p!?(1!7XHZZd*f-9dJhI.dJ$;"G-?3qFG**g\U><8chmHkQu1\Sqe<pp@a]st_TZ2-@?:Pt9+9OjIn66Jo-11,`d_EKPrDR5F%"`(?0[RkBkm<iUr^SjiL(<CPDr,!S8*57UZP([esm0d;N>l2-f*,8u1R@!B,\e=7kTqFuF9B6Ju_tDuS$1kCe\lEOp2L.5VRUTm,*!.nCb1o-U5]-ohR*[$n<\2VGAV1RBXemUI@FjXB2Th,k;Jj1P`>C]\rV7#4J+><Jrg14g[pZ<ZcS+Y7&prU6JGN"gH]6sY"!p7s,df8\'P!`[*Mq<n!:4AIlEIhUd9k\Qb%uo8]B>Rm*SAQr&,hgi^&(MO+d5IKeJn,YKmcacA_=eoY,6?mY.8YgO,QKsg$IFM3_p*&Kg:tQj=]a8(9VcMbCjP>l)&*h5g4\E7a*5JkkY(U?[`A_8BHO6jH^j:#:ClD"LiB)%ND"+WD".eXTcPe!l9ac_,Aj3AWV!HsqC.Y8Rn0lEU"=f4i\`"cfSLHSa_0s+KS:q'@,%JXSDAn`j1c'em3JrHDPQ90'r3A0ut(ErS_Bujbl6_kf0ldSpdA2^PTnN+U>#`@[UhT.i9N#L+o$-SZYF2^rtJ$&*RN*SX8bDNJ`g3+<.jMJp+ZVfG"sC1i+BE?a+pNieo(07)\MsOmn8!oh#i(<hd@7C'#!b*ndR:H+(#VGfMX$WhC0_p(9_D,ii_piLRR=k-q\?Suk*t%opA181'ORM9%n8`t.gh&30O-;QeoqHea!&181dEDgD%bc[\l#J\eW`gNT1Y2fn7r1u'X"M]1a:jHbmMn^[](Pe_bqra!DTO%j4QS-F?",BhOb-4*q$]<8trhZ_d6nU?sO`#)&H8P`P\]^%43o%8;l'/aQYJ92]qb"eY\&+aNd4@l!u"oSW4:Q>BN6C,=@?QQK%@<ZL/U\MB*QI--=FEQn7gC[urRS.Y7&LL*@l"2.lND%pR0n]3R#E`A(UgbHaHljs?)LKXqX;ps$2"5%(u_8kFQT]I>UH*ru#Pmu7G9PQ.^`$g_f>U_<u;94$Pj/4-lqc(]6rII2s+2%lh@o:tMUR]J;PTc3\W.(.E"?l.,ho+\(<jpb(#_AqbG@/Nk(3Zon.619*tDu/eSER,U\TB-dC>;XZ^Jcs_Kk6+AIo,qQCMP%iP+'&t^Jk,Bf3D]0JcHH#6i"95>]=?q9R[7Y,_"GqXoact<Y,eR\'9Mi'0c.)4:b7U!EXK+IE0P.QM(&SuGn^SV\HcF;(GuY=BbqTB\?lic`fs6$2UU+>eZuM)T_7T1q7.CrEdf<GO<?AGEc?`XJpo>L4?FpnZVN0>PL#X+s=\[o8'bnsjSnuH+/ZRPk"nZmJVXIi<sf*1Q9f8Mo[SG8i3R$P8/a2ekV1'@Hh\`^n->5uRCBjR>#5O;(7f?q1lVruBVWs5'Z[Y29,kE$m`DmGQeJU)Qr>?`2do)3"n[WM?f[V#6,;`F4OQoCRW=5Kf=rD.X)h7]HIo&Lcg=BImXsl-9MfFVhm2]`S3?5i4DC/*nQAB\*O0IqSa)b5>f(5K"08]iOnEl(05UraH2Sj*>OW(Cj&ar=gN5RMgML2,t`.(;OV57;a\"WJ.`MGRVjlZPkn-q',XC1*HSu\S3uoF^#`7pb1/For9`A9X2<2W<Q1OSLRZl&t9Hf?SIM)r8'!MOh=@H'Ih>_CRlbboG1BC`ekr'rDZ_95c:!YYNOUMbsuo`,O(O0ZH5m+6h@b=kN<EHRb?3WOg,BKu(*:R>9uAk#[EbYbK!Tp(WF"5G_,YA"3lU"b!=SO"\;gSn(/`g:E)P]!*>ep^p!MXRTCsFg%K!?Gotd,$ei<,i2?l"cLn4T+@,^[aK'0G.*BY1jKNgRhrUXaC3A.HBG_B_CCNQ%/uCPObW3He%8rW%VhM6eNaFBAY2^>j5m7XiQ&@'0)occRtr+BqKL&gCdb/:G!iOEqruWm)L2G;9%C>H;_1SR0mtkTh^<n+fPE72"T[PKH_[@,!>aD;P.uJ*j=nZJpNqS)P5/>F=4`t+Z^kAA'Xc?Hho2"!aV;Gl.B"SM:o1WNUtSd=S;cfc%!h;-ui.)2Co$JRFPp[jBnLOX\+<W:GR%b\2"2^UE2$rdq52/5ABJ1;kc8umK>@V?3Lc6paVePG>39UW]"\+"tugO`nkl#l:_Z:Xlco_E^/g?$>[hq(jp#+$.B.Nk(dq5crTJaa@-V\Qeje,MBi)#(f`n=B!UmN%a=Qjo]c%B=`uq2`r:U/miJi'HR(tP8'3i:VHLtPB2C_i+r8hO\f7&tU:/LS`WKrjpi=f/!"O[[,UlF@jp_]MBr^j]f?#AUAl_VpNOtH<>81nfF6Gd?^uj:5ILTX&e[9K\l:rOPUiK*&RZoa>cub&8u:)ul+>ghS2#XImojMePKNRdD`CS%"m]TJ\Q2YBfj5<Wflma$;*DHcmIlf0f24nD+E!j$k@Y$A?RdB#kM-s(e))DJ`<pB])b9V_Br^*q&Cc8@p+K92k1t<Gik`fn>"3Q#Rg[uMW*jTI2^IdF7u1cPOg;7HG(E_'QEYKLp[9k-JmLZ^="ge07rAg3hb%[G#5r3lgpG3-#^==!O5Ni%R!(^gD>qpcs?Yp;GU'\k:-PXt*'i(W!$fF3`+N6<e_)FB>@"G4Zo=AH>8s%iNeE4n]=7-n(:Z$N65ABq@5%>!!>tKb\l[O`?VcFf,>a!u7)`aPS^@i%R5^CF8=?BC(&`#(q,"1!>Wl`ORZ%:G2K\2pF<4SmY&!aIH/?W-1Ra/p<bdb>-=,,+m,\WRn3V9nt69_E(u<[hmJI4u.J$Ri>ghO&$d0ge-gE9RcR'FPYVk]@qG4P6(>r67LF4.o`=#<_5YV6m\jRa;.j5]lWHr&E.OE.%2k7cNPrl_hd$G9/8k*r(Cd2+1pN3Vf]a\[pgmb/jK0pi*Qkne`t+'o'GR)X7#d=H$]"`';JPt<ifanEU%4>.HE/+o=p#Aoh)bGpB2RQS`\_^<@*5:o5,J_B,`2^11Q%Btgt<`:!tL<p*]$'mE9Us2h7`iQrMY-4E-[!r]A$C"lD](.p7pS6$\fc5VL5&icb@&6-dYmsZdoQ#E]GMp#ELrjGu/Q5!IpYL`V6qE9;9bA)Q>@XnT'i%bG!^!N'[H@JY@DkqD=lrudaQ9_7/Na7[<41.lMte%m:`/Z5#F+@_BasR6)_H":T!,1-P/uH'+IdOd+Z/72\l3-1p"CV#'??%JK_Mm8)*r,\]TnDslB4h*u=r>:GAT<!d0Ip+.!%oU-c1W[%-`B!\XqP9/:0[dt!n%%E8T"a]%Z-D?Zi:Yt%8rlp0)u<i/Ti]7WI*MA"paS)DAg7@GD4J$D>;nI#/K<tI\A62]BG[!W#sWMum%6Y!HHQ^78Tb$A8t=@?/G^okMJ(OO`l;S$FRV*<BMo+?\</kBfn,?C5qqXb`@1>)$*c5U@<q+>sI#qd9l_9UhILB)T1LcKtW^f@uUQm&rd9RoH3c<RON0s&+t^O[-/\5_5kAO22q8'T/)TJ4caMXPgdUd"4)4Ej*LD5DF/4\Dj3?E>*U*p@(rA8q=Mi)j;46mM8=fqT!C^ln4l[DJUr[Eq`T<l_kjOJQeWoV$B^jnF(VT1JZ(9%K[><XD'h2>pik%>PiJ53BOAJ0N;AhuX14^/F=e3T8V\s81F-ilH@6K++C4QBaXP7I6-UOMbeT)q:'dH;\QA@'6Wi=*\I=TLiolrO8Lq]p75/D['d`,isq(\<R[)dQnF]f]$fgfuDVO]:BpK)dA!tZ;Cs:B>i])e&-\<Whs)P2+MV.MX>`lo.#@LVsS4^mR<[4)*a10m+3EDYKV>\N(C0C)1C3Eok(39LF=#Va\qGqtmHef;%s[5KsqELqM$\i1(EFGQ.atHXYFsS=<^O]5B]bcPgRFNB6K=P:G-'g+%b5Cm\-s)5LOF"Yi)416j.9HNk8i*541rU%)%(2!tUpffeed*Qf@uIa#<u_o4/]3&Sk5Z]0ultqc3qZXa%UJ3f.kci;>Nc*lFKdVu25G6d\k6fXA5P+Ri9LMdf&/.4`M]%R6YS&7`[LoOZYq84cWLibXSdm&e?)KT2Q5Gg([Rs&.B]kKfTkVK^%ds0B`u,PSqf(RVXK5>^+,,^*$pY;=1gQ[Ee;!W=E&[(Wg0Ae%L6NH\jRF0fMtBn2^B#Znf%`'/SO)Lc5`?U85T2.Er-@+`YL`\1k*u2B$d5Xc;>I?TLjGILA_02cX&6'u)GWS%B%diZUHcX:_b,p'Ft9;T_]"E\0_lhX`_@VUAC+`'6)S[1@N0TO9mA0&&ZI/<<M!X8/2BHJ^Hr=,B`o0:Xogh<:D^_HXUg#)fi!ffq_W)+gHDg&r!26#2<lapC_6f$4t$EemOF6Vm#]LlLuUTA;jkHD,86iA>!!F\j!4SX1C:R`7f`C7iW22.@N!6-ZN#]8`/qPIdh$pFsa17ToTj3]!oT';;tD'in)=MG:b7]u2^A,O@nlJ_F+[QaiusL25$/c4G:Ws1kUTOa*+6;%3skl,LUu1)PL8:BKQmcTf#FYH:Qa=K-9ku+bh*fX8:#P+]=],loadstring,coroutine.resume,next,bit32.rshift,buffer.fromstring,table.concat,bit32.band,string.byte,buffer.writeu8,string.rep,buffer.writeu32,table.freeze,buffer.copy,buffer.readf32,type,getfenv,bit32.bxor,nil,table.move,buffer.readi16,buffer.readf64,buffer.readi8,...)]==], LP_DEC, lpMark, runnerWarn, LP_COMPILE, lpCompileOffSandbox, GENV, HOST_URL, SCRIPT_ID)
local TOKEN_KEY = nil
local function decryptXOR(hexText, seedKey)
    return decryptXORNative(hexText, seedKey .. (TOKEN_KEY or SECRET_KEY))
end
local DEVICE_ID_FILE = "luaprotect_device.id"
local function persistentDeviceId()
    local id
    pcall(function()
        if isfile and readfile and isfile(DEVICE_ID_FILE) then
            local saved = tostring(readfile(DEVICE_ID_FILE)):gsub("%s", "")
            if saved:match("^LP%-%x+$") and #saved >= 35 then id = saved end
        end
    end)
    if id then return id end
    pcall(function()
        if not writefile then return end
        local http = LPX.svc("HttpService")
        local fresh = "LP-" .. (http:GenerateGUID(false) .. http:GenerateGUID(false)):gsub("[^%x]", ""):lower()
        writefile(DEVICE_ID_FILE, fresh)
        if isfile and readfile and isfile(DEVICE_ID_FILE) and tostring(readfile(DEVICE_ID_FILE)):gsub("%s", "") == fresh then id = fresh end
    end)
    return id
end
local hwid = "Fallback-HWID-" .. tostring(userId)
pcall(function()
     
     
     
    local fn = gethwid or (syn and syn.gethwid)
    local value
    if fn then
        local ok, v = pcall(fn)
        if ok and (type(v) == "string" or type(v) == "number") and tostring(v):gsub("%s", "") ~= "" then value = v end
    end
    if value ~= nil then hwid = value else hwid = persistentDeviceId() or hwid end
end)
local executor = "Unknown"
pcall(function()
    local function getVal(fnName)
        if getgenv then
            local ok, val = pcall(function() return getgenv()[fnName] end)
            if ok and val ~= nil then return val end
        end
        if GENV then
            local ok, val = pcall(function() return _G[fnName] end)
            if ok and val ~= nil then return val end
        end
        if GENV then
            local ok, val = pcall(function() return shared[fnName] end)
            if ok and val ~= nil then return val end
        end
        local bare = ({
            identifyexecutor = function() return identifyexecutor end,
            getexecutorname = function() return getexecutorname end,
            getexecutor = function() return getexecutor end,
            getexecutorinfo = function() return getexecutorinfo end,
        })[fnName]
        if bare then
            local ok, val = pcall(bare)
            if ok and val ~= nil then return val end
        end
        return nil
    end

    local idFn = getVal("identifyexecutor")
        or getVal("getexecutorname")
        or getVal("getexecutor")
        or (syn and syn.identifyexecutor)
        or (delta and delta.identifyexecutor)
        or (fluxus and fluxus.identifyexecutor)

    if type(idFn) == "function" then
        local ok, res1, res2 = pcall(idFn)
        if ok and res1 then
            if type(res1) == "string" and res1 ~= "" then
                local ver = (type(res2) == "string" and res2 ~= "") and (" " .. res2) or ""
                executor = res1 .. ver
            elseif type(res1) == "table" then
                executor = tostring(res1.name or res1.Name or res1[1] or "Unknown")
            end
        end
    end

    if executor == "Unknown" then
        local infoFn = getVal("getexecutorinfo")
        if type(infoFn) == "function" then
            local ok, info = pcall(infoFn)
            if ok and info then
                if type(info) == "table" then
                    executor = tostring(info.name or info.Name or info[1] or "Unknown")
                elseif type(info) == "string" and info ~= "" then
                    executor = info
                end
            end
        end
    end

    if executor == "Unknown" then
        if getVal("POTASSIUM_LOADED") or getVal("potassium") then executor = "Potassium"
        elseif getVal("SOLARA_LOADED") or getVal("solara") then executor = "Solara"
        elseif getVal("WAVE_LOADED") or getVal("wave") then executor = "Wave"
        elseif getVal("DELTA_LOADED") or getVal("delta") then executor = "Delta"
        elseif getVal("CODEX_LOADED") or getVal("codex") then executor = "Codex"
        elseif getVal("MACSPLOIT_LOADED") or getVal("macsploit") then executor = "MacSploit"
        elseif getVal("VELOCITY_LOADED") or getVal("velocity") then executor = "Velocity"
        elseif getVal("VOLT_LOADED") or getVal("volt") then executor = "Volt"
        elseif getVal("XENO_LOADED") or getVal("xeno") then executor = "Xeno"
        elseif getVal("SWIFT_LOADED") or getVal("swift") then executor = "Swift"
        elseif getVal("KRNL_LOADED") or getVal("krnl") then executor = "KRNL"
        elseif getVal("HYDROGEN_LOADED") or getVal("hydrogen") then executor = "Hydrogen"
        elseif getVal("FLUXUS_LOADED") or getVal("fluxus") then executor = "Fluxus"
        elseif getVal("ARCEUS_LOADED") or getVal("arceus") then executor = "Arceus"
        elseif getVal("CELERY_LOADED") or getVal("celery") then executor = "Celery"
        elseif getVal("APPLEWARE_LOADED") or getVal("appleware") then executor = "Appleware"
        elseif getVal("CUBIX_LOADED") or getVal("cubix") then executor = "Cubix"
        elseif getVal("NEZUR_LOADED") or getVal("nezur") then executor = "Nezur"
        elseif getVal("REAL_LOADED") or getVal("real") then executor = "Real"
        elseif getVal("MADIUM_LOADED") or getVal("madium") then executor = "Madium"
        elseif getVal("COSMIC_LOADED") or getVal("cosmic") then executor = "Cosmic"
        elseif syn then executor = "Synapse" end
    end
end)

 
 
 
 
 
 
 
 
local isLowSyncExecutor = false
pcall(function()
    local execLower = string.lower(tostring(executor or ""))
    isLowSyncExecutor = execLower:find("xeno", 1, true) ~= nil
        or execLower:find("solara", 1, true) ~= nil
        or execLower:find("delta", 1, true) ~= nil
        or execLower:find("potassium", 1, true) ~= nil
        or execLower:find("arceus", 1, true) ~= nil
        or execLower:find("^real%f[%A]") ~= nil
    LP_NET.emulated = execLower:find("xeno", 1, true) ~= nil or execLower:find("solara", 1, true) ~= nil
end)

local isEnvironmentTampered = false
pcall(function()
    if type(math) ~= "table" or type(math.floor) ~= "function" then isEnvironmentTampered = true end
    if type(string) ~= "table" or type(string.byte) ~= "function" or type(string.char) ~= "function" then isEnvironmentTampered = true end
    if type(table) ~= "table" or type(table.concat) ~= "function" or type(table.insert) ~= "function" then isEnvironmentTampered = true end
    if type(bit32) ~= "table" or type(bit32.bxor) ~= "function" then isEnvironmentTampered = true end
end)
if isEnvironmentTampered then
    SECRET_KEY = string.reverse(tostring(SECRET_KEY)) .. "_TAMPERED"
end

local SCRIPT_TAG = (SCRIPT_ID ~= "" and SCRIPT_ID ~= "{{SCRIPT_ID}}") and tostring(SCRIPT_ID) or "default"
local _LP_STORE = nil
pcall(function()
    local g = (getgenv and getgenv()) or GENV or GENV
    if g then
        if type(g._luaprotect_store) ~= "table" then
            g._luaprotect_store = {
                sockets = {},
                sessions = {},
                invocations = {},
                executed = {},
                keys = {},
                rids = {},
                run_ids = {}
            }
        end
        _LP_STORE = g._luaprotect_store
         
         
        if type(_LP_STORE.closed) ~= "table" then _LP_STORE.closed = setmetatable({}, { __mode = "k" }) end
        if getgenv then getgenv()._luaprotect_store = _LP_STORE end
        if GENV then GENV._luaprotect_store = _LP_STORE end
    end
end)

if _LP_STORE then
    if _LP_STORE.fk_keys and _LP_STORE.fk_keys[SCRIPT_TAG] then FK.sk = _LP_STORE.fk_keys[SCRIPT_TAG] end
end

 
if _LP_STORE then
    if type(_LP_STORE.own) ~= "table" then _LP_STORE.own = {} end
    if type(_LP_STORE.own[SCRIPT_TAG]) ~= "table" then _LP_STORE.own[SCRIPT_TAG] = LP_NET.own end
    LP_NET.own = _LP_STORE.own[SCRIPT_TAG]
end
lpMark("store ready")
local _SAFE_GE = safeGenv()
local _PARENT_WS = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE.sentinel_ws) or (GENV and GENV.sentinel_ws) or (GENV and GENV.sentinel_ws)) or nil)
local _PARENT_KEY = (_LP_STORE and _LP_STORE.keys[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_key) or (GENV and GENV._luaprotect_key) or (GENV and GENV._luaprotect_key)) or nil)
local _PERSISTED_RUNNER_ID = (_LP_STORE and _LP_STORE.rids[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_rid) or (GENV and GENV._luaprotect_rid) or (GENV and GENV._luaprotect_rid)) or nil)
local _PERSISTED_RUN_ID = (_LP_STORE and _LP_STORE.run_ids[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_run_id) or (GENV and GENV._luaprotect_run_id) or (GENV and GENV._luaprotect_run_id)) or nil)
if IS_TELEPORT_RECONNECT then
    if HANDOFF_RUNNER_ID ~= "" then _PERSISTED_RUNNER_ID = HANDOFF_RUNNER_ID end
    if HANDOFF_KEY ~= "" then _PARENT_KEY = HANDOFF_KEY end
    if HANDOFF_RUN_ID ~= "" then _PERSISTED_RUN_ID = HANDOFF_RUN_ID end
end
local IS_NESTED_IMPORT = ((_CFG.NESTED_IMPORT ~= nil and _CFG.NESTED_IMPORT ~= "") and _CFG.NESTED_IMPORT or "{{NESTED_IMPORT}}") == "1"
local IS_FRESH_FALLBACK = false
local MY_LAST_CONNECT_ATTEMPT = 0
local INVOCATION_MARKER = table.concat({
    tostring(os.time()),
    tostring(math.floor(os.clock() * 1000000)),
    tostring(math.random(100000, 999999)),
    tostring({})
}, ":")
local INVOCATION_OWNER = (safeGenv() and safeGenv().sentinel_invocation)
    or (GENV and GENV.sentinel_invocation)
    or (GENV and GENV.sentinel_invocation)
if _LP_STORE and _LP_STORE.invocations[SCRIPT_TAG] then
    INVOCATION_OWNER = _LP_STORE.invocations[SCRIPT_TAG]
elseif SCRIPT_TAG ~= "default" then
    INVOCATION_OWNER = nil
end
if not IS_NESTED_IMPORT and not IS_TELEPORT_RECONNECT then
    if _LP_STORE then _LP_STORE.invocations[SCRIPT_TAG] = INVOCATION_MARKER end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_invocation = INVOCATION_MARKER end end
        if GENV then GENV.sentinel_invocation = INVOCATION_MARKER end
    end
    INVOCATION_OWNER = INVOCATION_MARKER
    if _LP_STORE then _LP_STORE.executed[SCRIPT_TAG] = {} end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge._luaprotect_executed = {} end end
        if GENV then GENV._luaprotect_executed = {} end
    end
end
local canUseParentImport = false
if IS_NESTED_IMPORT and not canUseParentImport then
    IS_FRESH_FALLBACK = true
end
if canUseParentImport then
    local parentImportSucceeded = false
    local requestFunc = (syn and syn.request) or request or http_request or (http and http.request)
    local childRunnerId, childKey = nil, nil
    local importCheck = nil
    local importRequestId = nil
    do
        local keyUrl = HOST_URL .. "/api/runner-key?scriptId=" .. SCRIPT_ID
        local keyBody = nil
        local IMPORT_KEY_MAX_RETRIES = 3
        for _attempt = 1, IMPORT_KEY_MAX_RETRIES do
            keyBody = nil
            importCheck = nil
            local requestTransportFailed = false
            local statusCode = nil
            if requestFunc then
                local ok, res = pcall(requestFunc, { Url = keyUrl, Method = "GET" })
                if ok and res then
                    importCheck = tostring(res.StatusCode or res.status or "unknown")
                    importRequestId = res.Headers and (res.Headers["X-LuaProtect-Request-Id"] or res.Headers["x-luaprotect-request-id"])
                    statusCode = tonumber(res.StatusCode or res.status)
                    if statusCode == 200 then
                        keyBody = res.Body
                    elseif statusCode == 429 then
                        local retryAfter = 5
                        pcall(function()
                            local h = res.Headers or res.headers or {}
                            local ra = h["Retry-After"] or h["retry-after"]
                            if ra then retryAfter = tonumber(ra) or 5 end
                        end)
                        waitWithCountdown(retryAfter)
                    end
                else
                    importCheck = "request-error"
                    requestTransportFailed = true
                end
            else
                requestTransportFailed = true
            end
            if not keyBody and requestTransportFailed and statusCode ~= 429 then
                local ok, response = pcall(function() return game:HttpGet(keyUrl) end)
                if ok then keyBody = response else importCheck = importCheck or "httpget-error" end
            end
            if keyBody then break end
        end
        if keyBody then
            local ok, data = pcall(HttpService.JSONDecode, HttpService, keyBody)
            if ok and data and data.runnerId and data.key then
                childRunnerId = tostring(data.runnerId)
                childKey = tostring(data.key)
            end
        end
    end
    if childKey and childRunnerId then
        local url = HOST_URL .. ("/api/script-content/") .. SCRIPT_ID
        local timestamp = tostring(os.time())
        pcall(function()
            local serverTime = workspace:GetServerTimeNow()
            if serverTime and serverTime > 0 then timestamp = tostring(math.floor(serverTime)) end
        end)
        local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        local nonce = {}
        local rng = Random.new()
        for _ = 1, (16) do
            local idx = rng:NextInteger(1, #chars)
            table.insert(nonce, chars:sub(idx, idx))
        end
        nonce = table.concat(nonce)
        local sigPayload = tostring(userId) .. "." .. tostring(hwid) .. "." .. timestamp .. "." .. nonce .. ".0"
        local signature = sha256.hmac(childKey, sigPayload)
        local body = nil
        local bodyFromSigned = false
        if requestFunc then
            local ok, res = pcall(requestFunc, { Url = url, Method = "GET", Headers = {
                ["X-Signature"] = signature, ["X-Timestamp"] = timestamp, ["X-Nonce"] = nonce,
                ["X-User-Id"] = tostring(userId), ["X-Hwid"] = tostring(hwid), ["X-Runner-Id"] = childRunnerId
            }})
            if ok and res and res.StatusCode == 200 then body = res.Body; bodyFromSigned = true end
        end
        if not body and not bodyFromSigned then
            importCheck = importCheck or "signed-request-failed"
        end
        if body then
            local refused = false
            if not bodyFromSigned then
                if body:sub(1, 1) == "{" then
                    pcall(function()
                        local data = HttpService:JSONDecode(body)
                        if data and (data.error or data.message) then
                            runnerWarn("Import error: " .. tostring(data.error or data.message))
                        end
                    end)
                    refused = true
                elseif body:sub(1, 2) == "--" then
                    runnerWarn("Import refused: " .. body:sub(1, 120))
                    refused = true
                end
            end
            if not refused then
                body = body:gsub("\239\187\191", "")
                body = body:gsub("\226\128[\139-\143]", "")
                local fn, err = loadstring(body)
                if fn then
                    parentImportSucceeded = true
                    local execOk, execErr = pcall(fn)
                    if not execOk then
                        runnerWarn("Import execution error: " .. tostring(execErr))
                    end
                else
                    runnerWarn("Import loadstring error: " .. tostring(err))
                end
            end
        else
            local suffix = importCheck and (" (API check " .. tostring(importCheck) .. (importRequestId and (", request " .. tostring(importRequestId)) or "") .. ")") or ""
            runnerQuiet("Failed to import script " .. SCRIPT_ID .. suffix)
        end
    else
        runnerQuiet("Could not mint import key for " .. SCRIPT_ID .. " - falling back to live delivery")
    end
    if parentImportSucceeded then return end
    IS_FRESH_FALLBACK = true
end
if IS_FRESH_FALLBACK and not IS_TELEPORT_RECONNECT then
    if _LP_STORE then _LP_STORE.invocations[SCRIPT_TAG] = INVOCATION_MARKER end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_invocation = INVOCATION_MARKER end end
        if GENV then GENV.sentinel_invocation = INVOCATION_MARKER end
    end
    INVOCATION_OWNER = INVOCATION_MARKER
end
 
 
 
local fetchRunnerKey, makeRequest
do
    local function G(k)
        if false then return nil
        elseif k == "userId" then return userId
        elseif k == "HOST_URL" then return HOST_URL
        elseif k == "SECRET_KEY" then return SECRET_KEY
        elseif k == "RUNNER_ID" then return RUNNER_ID
        elseif k == "waitWithCountdown" then return waitWithCountdown
        elseif k == "TOKEN_KEY" then return TOKEN_KEY
        elseif k == "hwid" then return hwid
        elseif k == "executor" then return executor
        end
    end
    local function S(k, v)
        if false then return
        elseif k == "SECRET_KEY" then SECRET_KEY = v
        elseif k == "RUNNER_ID" then RUNNER_ID = v
        elseif k == "TOKEN_KEY" then TOKEN_KEY = v
        end
    end
    local E = { safeGenv = safeGenv, HttpService = HttpService, encodeJSON = encodeJSON, IS_TELEPORT_RECONNECT = IS_TELEPORT_RECONNECT, SCRIPT_ID = SCRIPT_ID, SCRIPT_TAG = SCRIPT_TAG, _LP_STORE = _LP_STORE, _PARENT_KEY = _PARENT_KEY, _PERSISTED_RUNNER_ID = _PERSISTED_RUNNER_ID, _PERSISTED_RUN_ID = _PERSISTED_RUN_ID }
    local bind = LP_BIND
    fetchRunnerKey, makeRequest = bind(E, G, S)
end
 
lpMark("closing old socket")
pcall(function()
    local existing = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
    if not existing and SCRIPT_TAG == "default" then
        existing = (getgenv and getgenv().sentinel_ws)
            or (GENV and GENV.sentinel_ws)
            or (GENV and GENV.sentinel_ws)
    end
     
     
     
     
     
     
    if _LP_STORE then _LP_STORE.sockets[SCRIPT_TAG] = nil end
    if SCRIPT_TAG == "default" then
        if getgenv and getgenv().sentinel_ws == existing then getgenv().sentinel_ws = nil end
        if GENV and GENV.sentinel_ws == existing then GENV.sentinel_ws = nil end
        if GENV and GENV.sentinel_ws == existing then GENV.sentinel_ws = nil end
    end
end)
lpMark("old socket closed")
LP_DEC.gc()
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge.sentinel_reconnect = false end end
end
local function openWebSocket(wsUrl)
    local errs = {}
    local function try(name, fn)
        local ok, ws = pcall(fn, wsUrl)
        if ok and ws then
             
             
             
            if _LP_STORE then
                local keep = _LP_STORE.keep
                if not keep then keep = {}; _LP_STORE.keep = keep end
                keep[#keep + 1] = ws
            end
            return ws
        end
        errs[#errs + 1] = name .. ": " .. (ok and "returned nothing" or tostring(ws):gsub("%s+", " "):sub(1, 120))
    end
    local ws
    if WebSocket and WebSocket.connect then ws = try("WebSocket.connect", WebSocket.connect); if ws then return ws end end
    if WebSocket and WebSocket.new then ws = try("WebSocket.new", WebSocket.new); if ws then return ws end end
    if websocket and websocket.connect then ws = try("websocket.connect", websocket.connect); if ws then return ws end end
    if syn and syn.websocket and syn.websocket.connect then ws = try("syn.websocket", syn.websocket.connect); if ws then return ws end end
    return nil, (#errs > 0 and table.concat(errs, "; ") or "no WebSocket API")
end
local LP_POLL = { failStreak = 0, skipDelay = false, untilAt = 0 }
LP_POLL.diagSent, LP_POLL.diagSeen = 0, {}
function LP_POLL.diag(kind, message, detail, phase)
    pcall(function()
        local reqFn = LP_POLL.requestFn()
        if not reqFn or (LP_POLL.diagSent >= 8 and kind ~= "gave_up") or LP_POLL.diagSent >= 12 then return end
        local key = tostring(kind) .. "|" .. tostring(message)
        local nowT = os.time()
        if LP_POLL.diagSeen[key] and nowT - LP_POLL.diagSeen[key] < 30 then return end
        LP_POLL.diagSeen[key] = nowT
        LP_POLL.diagSent = LP_POLL.diagSent + 1
        local event = {
            kind = kind, message = tostring(message or ""):sub(1, 400), detail = ((detail and tostring(detail) or "") .. (__lpAt > 0 and (" [checkpoint " .. __lpAt .. "]") or "")):sub(1, 1500),
            phase = phase, executor = tostring(executor), scriptId = SCRIPT_ID, userId = tostring(userId),
            version = LP_RUNNER_BUILD .. (nil and (" ctn " .. tostring(nil)) or " plain"),
            placeId = tostring(game.PlaceId), transport = (LP_POLL.active() and "https" or "ws"),
            wsHost = WS_URL:match("^wss?://([^/:]+)"), attempts = LP_POLL.diagSent, release = _CFG.RUNNER_RELEASE,
        }
        task.spawn(function()
            pcall(reqFn, {
                Url = HOST_URL .. "/api/runner-diag", Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = encodeJSON({ events = { event } }),
            })
        end)
    end)
end
function LP_POLL.requestFn() return (syn and syn.request) or request or http_request or (http and http.request) end
function LP_POLL.hasWsApi()
    return ((WebSocket and (WebSocket.connect or WebSocket.new)) or websocket or (syn and syn.websocket)) ~= nil
end
function LP_POLL.active()
    local at = (_LP_STORE and _LP_STORE.pollUntil) or LP_POLL.untilAt
    return os.time() < at
end
function LP_POLL.noteWsFailure(reason, immediate)
    LP_POLL.failStreak = LP_POLL.failStreak + (immediate and 2 or 1)
    LP_POLL.diag("ws_failed", reason or "WebSocket failed", "failure " .. LP_POLL.failStreak, "connect")
    if LP_POLL.failStreak < 2 or LP_POLL.active() or not LP_POLL.requestFn() then return false end
    LP_POLL.failStreak = 0
    LP_POLL.untilAt = os.time() + 1800
    if _LP_STORE then _LP_STORE.pollUntil = LP_POLL.untilAt end
    LP_POLL.skipDelay = true  
    LP_POLL.diag("fallback_on", "WebSocket blocked; switched to the HTTPS fallback", reason, "connect")
    return true
end
 
 
 
function LP_POLL.noteOpenFailure(err)
    LP_POLL.diag("fallback_failed", "HTTPS fallback could not open: " .. tostring(err or "unknown"):sub(1, 160), nil, "connect")
    if not LP_POLL.hasWsApi() then return end
    LP_POLL.untilAt = 0
    if _LP_STORE then _LP_STORE.pollUntil = nil end
end
function LP_POLL.call(path, body)
    local requestFunc = LP_POLL.requestFn()
    if not requestFunc then return 0, "" end
    local ok, res = pcall(requestFunc, {
        Url = HOST_URL .. "/api/lp/" .. path, Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = encodeJSON(body),
    })
    if not ok or type(res) ~= "table" then return 0, tostring(res) end
    local status = tonumber(res.StatusCode or res.status or res.status_code) or (res.Success == true and 200 or 0)
    return status, res.Body or res.body or ""
end
function LP_POLL.open(token)
    local status, text = LP_POLL.call("open", { token = token })
    if status ~= 200 then
        return nil, (status == 0 and ("no response (" .. tostring(text):sub(1, 100) .. ")") or ("HTTP " .. tostring(status) .. " " .. tostring(text):gsub("%s+", " "):sub(1, 100)))
    end
    local okDecode, info = pcall(HttpService.JSONDecode, HttpService, text)
    if not okDecode or type(info) ~= "table" or type(info.sid) ~= "string" then return nil, "unexpected open response" end
    local sid = info.sid
    local S = {}
    local closed = false
    local handlers = { message = {}, close = {}, error = {} }
    local function signal(list)
        return { Connect = function(_, fn)
            list[#list + 1] = fn
            return { Disconnect = function()
                for i, h in ipairs(list) do if h == fn then table.remove(list, i); break end end
            end }
        end }
    end
    S.OnMessage, S.OnClose, S.OnError = signal(handlers.message), signal(handlers.close), signal(handlers.error)
    local function fireClose(code, reason)
        if closed then return end
        closed = true
        for _, h in ipairs({ table.unpack(handlers.close) }) do task.spawn(h, code, reason) end
    end
    local outq, sent, flushing = {}, 0, false
    local function flush()
        if flushing or closed then return end
        flushing = true
        task.spawn(function()
            local attempt = 0
            while #outq > 0 and not closed do
                local n, bytes = 0, 0
                for i = 1, math.min(#outq, 32) do
                    if n > 0 and bytes + #outq[i] > 180000 then break end
                    n, bytes = n + 1, bytes + #outq[i]
                end
                local batch = {}
                for i = 1, n do batch[i] = outq[i] end
                local status = LP_POLL.call("send", { sid = sid, seq = sent, f = batch })
                if status == 200 then
                    attempt = 0
                    for _ = 1, n do table.remove(outq, 1) end
                    sent = sent + n
                elseif status == 404 or status == 409 then
                    break  
                elseif status == 400 or status == 413 then
                    for _ = 1, n do table.remove(outq, 1) end
                    sent = sent + n
                else
                    attempt = attempt + 1
                    if attempt > 5 then fireClose(1006, "poll transport error (upload failed)"); break end
                    task.wait(math.min(0.5 * 2 ^ attempt, 8))
                end
            end
            flushing = false
        end)
    end
    function S:Send(data)
        if closed then error("socket closed") end
        outq[#outq + 1] = tostring(data)
        task.defer(flush)
    end
    function S:Close()
        if closed then return end
        task.spawn(LP_POLL.call, "close", { sid = sid })
        fireClose(1000, "")
    end
    task.spawn(function()
        local ack, fails = 0, 0
        while not closed do
            local startedAt = os.clock()
            local status, body = LP_POLL.call("poll", { sid = sid, ack = ack })
            if closed then break end
            if status == 200 then
                local okDecode2, d = pcall(HttpService.JSONDecode, HttpService, body)
                if okDecode2 and type(d) == "table" then
                    fails = 0
                    local first = tonumber(d.s) or (ack + 1)
                    local frames = type(d.f) == "table" and d.f or {}
                    for i, frame in ipairs(frames) do
                        if first + i - 1 == ack + 1 then
                            ack = ack + 1
                            for _, h in ipairs({ table.unpack(handlers.message) }) do task.spawn(h, frame) end
                        end
                    end
                    if type(d.c) == "table" then fireClose(tonumber(d.c[1]) or 1006, tostring(d.c[2] or "")); break end
                    if #frames == 0 and os.clock() - startedAt < 1 then task.wait(1) end
                else
                    fails = fails + 1
                    task.wait(1)
                end
            elseif status == 404 then
                fireClose(1006, "session expired")
                break
            elseif status == 429 then
                task.wait(2)
            else
                fails = fails + 1
                if fails >= 6 then fireClose(1006, "poll transport error (" .. tostring(status) .. ")"); break end
                task.wait(math.min(0.5 * 2 ^ fails, 8))
            end
        end
    end)
    return S
end
local lastConnectFailure = nil
local MAX_RETRIES = 5  
local MAX_RETRIES_AFTER_STABLE = 12
local lastFailWasTransient = false
local BASE_DELAY  = 2
local MAX_DELAY   = 60
local STABLE_CONNECTION_THRESHOLD_SECONDS = 10
local connectionOpenedAt   = nil
local stableConnectionSeen = false
local MAX_BUSY_RETRIES     = 6
local BUSY_MIN_DELAY       = 10
local lastCloseWasBusy     = false
local reconnectDisabled    = false
local hbThread = nil
 
 
local function lpSendWs(ws, data)
    if not ws then return false end
    local reg = _LP_STORE and _LP_STORE.closed
    if reg and reg[ws] then return false end
    if ws.Send then ws:Send(data) elseif ws.send then ws:send(data) end
    return true
end
local function closeWebSocket(ws)
    if not ws then return end
     
     
     
    local reg = _LP_STORE and _LP_STORE.closed
    if reg then
        if reg[ws] then return end
        reg[ws] = true
    end
    pcall(function()
        if ws.Close then ws:Close()
        elseif ws.close then ws:close()
        elseif ws.Disconnect then ws:Disconnect()
        elseif ws.disconnect then ws:disconnect() end
    end)
end
lpMark("session starting")
local maxSession = 0
if _LP_STORE and type(_LP_STORE.sessions[SCRIPT_TAG]) == "number" then
    maxSession = _LP_STORE.sessions[SCRIPT_TAG]
elseif SCRIPT_TAG == "default" then
    local _ge = safeGenv()
    if _ge and type(_ge.sentinel_session) == "number" then maxSession = math.max(maxSession, _ge.sentinel_session) end
    if GENV and type(GENV.sentinel_session) == "number" then maxSession = math.max(maxSession, GENV.sentinel_session) end
    if GENV and type(GENV.sentinel_session) == "number" then maxSession = math.max(maxSession, GENV.sentinel_session) end
end
local CURRENT_SESSION = (IS_TELEPORT_RECONNECT and tonumber(HANDOFF_SESSION_ID)) or (IS_TELEPORT_RECONNECT and maxSession) or (maxSession + 1)
local RUN_ID = (IS_TELEPORT_RECONNECT and _PERSISTED_RUN_ID) or (tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(CURRENT_SESSION))
if _LP_STORE then _LP_STORE.sessions[SCRIPT_TAG] = CURRENT_SESSION end
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge.sentinel_session = CURRENT_SESSION end end
    if GENV then GENV.sentinel_session = CURRENT_SESSION end
end
local function isCurrentSession()
    if reconnectDisabled then return false end
    if not IS_TELEPORT_RECONNECT and INVOCATION_OWNER then
        if _LP_STORE and _LP_STORE.invocations[SCRIPT_TAG] then
            if _LP_STORE.invocations[SCRIPT_TAG] ~= INVOCATION_OWNER then return false end
        elseif SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            if _ge and _ge.sentinel_invocation and _ge.sentinel_invocation ~= INVOCATION_OWNER then return false end
            if GENV and GENV.sentinel_invocation and GENV.sentinel_invocation ~= INVOCATION_OWNER then return false end
            if GENV and GENV.sentinel_invocation and GENV.sentinel_invocation ~= INVOCATION_OWNER then return false end
        end
    end
    if _LP_STORE and type(_LP_STORE.sessions[SCRIPT_TAG]) == "number" then
        if _LP_STORE.sessions[SCRIPT_TAG] > CURRENT_SESSION then return false end
    elseif SCRIPT_TAG == "default" then
        local _ge = safeGenv()
        if _ge and type(_ge.sentinel_session) == "number" and _ge.sentinel_session > CURRENT_SESSION then return false end
        if GENV and type(GENV.sentinel_session) == "number" and GENV.sentinel_session > CURRENT_SESSION then return false end
        if GENV and type(GENV.sentinel_session) == "number" and GENV.sentinel_session > CURRENT_SESSION then return false end
    end
    return true
end
waitWithCountdown = function(totalSeconds)
    if totalSeconds <= 0 then return end
    if totalSeconds > 120 then totalSeconds = 120 end
    for remaining = totalSeconds - 1, 0, -1 do
        if not isCurrentSession() then return end
        task.wait(1)
    end
end
 
if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] then
    _LP_STORE.sockets[SCRIPT_TAG] = nil
elseif SCRIPT_TAG == "default" then
    local _ge0 = safeGenv()
    if _ge0 and _ge0.sentinel_ws then _ge0.sentinel_ws = nil end
    if GENV and GENV.sentinel_ws then GENV.sentinel_ws = nil end
    if GENV and GENV.sentinel_ws then GENV.sentinel_ws = nil end
end
local EARLY_KEY = nil
pcall(function()
    local function pick(env)
        if type(env) ~= "table" then return nil end
        local v = env.script_key or env.Script_Key or env.SCRIPT_KEY or env.key or env.Key
        if v ~= nil and tostring(v):match("%S") then return v end
        return nil
    end
    if getgenv then EARLY_KEY = pick(getgenv()) end
    if not EARLY_KEY and _G then EARLY_KEY = pick(_G) end
    if not EARLY_KEY and shared then EARLY_KEY = pick(shared) end
    if not EARLY_KEY then
        for level = 1, 12 do
            local env, status = safeFenv(level)
            if status ~= "ok" then break end
            EARLY_KEY = pick(env)
            if EARLY_KEY then break end
        end
    end
end)
local function getProvidedKey()
    local k = nil
    pcall(function()
        if getgenv and (getgenv().script_key or getgenv().key) then k = getgenv().script_key or getgenv().key
        elseif _G and (_G.script_key or _G.key) then k = _G.script_key or _G.key
        elseif shared and (shared.script_key or shared.key) then k = shared.script_key or shared.key
        elseif getfenv then
            for level = 1, 12 do
                local env, status = safeFenv(level)
                if status ~= "ok" then break end
                if env and (env.script_key or env.key) then k = env.script_key or env.key end
                if k then break end
            end
        end
    end)
    if k == nil then k = EARLY_KEY end
    return k and tostring(k):gsub("^%s*(.-)%s*$", "%1") or ""
end
__lpAt = 0 or 0
if not fetchRunnerKey() then return end
if not IS_TELEPORT_RECONNECT then
    RUN_ID = tostring(RUNNER_ID) .. ":" .. RUN_ID
end
if _LP_STORE then _LP_STORE.run_ids[SCRIPT_TAG] = RUN_ID end
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge._luaprotect_run_id = RUN_ID end end
    if GENV then GENV._luaprotect_run_id = RUN_ID end
end
local AUTH = { pre = nil, rxAt = nil }  
AUTH.body = function(keyCode, isReconnect)
    return {
        userId = userId, username = username, placeId = placeId, jobId = jobId, gameId = gameId,
        hwid = hwid, scriptId = SCRIPT_ID, scriptName = SCRIPT_NAME, executor = executor,
        keyCode = keyCode, runnerId = RUNNER_ID, isReconnect = isReconnect or false, sessionId = CURRENT_SESSION, runId = RUN_ID,
        release = _CFG.RUNNER_RELEASE,
        caps = { chunks = true, fk = true, sec2 = true, sec3 = true, lazy = true }
    }
end
if not IS_TELEPORT_RECONNECT and isCurrentSession() then
    local pre = { done = false }
    AUTH.pre = pre
    task.spawn(function()
        local startedAt = os.clock()
        local r = table.pack(pcall(makeRequest, HOST_URL .. "/api/auth/token", AUTH.body(getProvidedKey(), false), false))
        if r[1] then
            pre.r = { r[2], r[3], r[4], r[5] }
        else
            pre.r = { false, "NETWORK_ERROR " .. tostring(r[2]) }
        end
        pre.ms = (os.clock() - startedAt) * 1000
        pre.done = true
        lpMark("auth reply")
        if pre.waiter then task.spawn(pre.waiter) end
    end)
end
local isKeyPromptClosed = false
local showKeyPromptPanel = (function(submitCallback, keyFlowUrl)
    local parentGui = getGuiParent()
    if not parentGui then return end
    cleanupExistingGui("LuaProtectKeyUI")

    local activeKeyFlowUrl = (keyFlowUrl ~= nil and keyFlowUrl ~= "") and keyFlowUrl or KEY_FLOW_URL
    activeKeyFlowUrl = (activeKeyFlowUrl and activeKeyFlowUrl ~= "{{KEY_FLOW_URL}}") and tostring(activeKeyFlowUrl):gsub("^%s*(.-)%s*$", "%1") or ""

     
    local m = UIK.Modal({
        name = "LuaProtectKeyUI", order = 35, parentGui = parentGui, icon = "key", banner = THEME_X.banner,
        title = (SCRIPT_NAME ~= "" and SCRIPT_NAME) or "Access key required",
        subtitle = "Paste the key from the key page to run it",
        onClose = function(reason)
            isKeyPromptClosed = true
            if reason == "button" then pcall(submitCallback, "") end
        end,
    })

    local input, submitBtn, status
    local function doSubmit()
        local text = input.get()
        if text == "" then
            input.setError(true)
            task.delay(1, function() pcall(input.setError, false) end)
            return
        end
        submitBtn.setLoading(true)
        status.Text = "Checking key"
        submitCallback(text)
        m.close("submit")
    end

    input = UIK.Input({
        placeholder = "Access key", icon = "key", mono = true, order = 1, parent = m.body,
        keyHint = (not UIK.isMobile()) and "Enter ⏎" or nil,
        onSubmit = function() doSubmit() end,
    })
    m.watchKeyboard(input.box)
    submitBtn = UIK.Button({ text = "Continue", iconRight = "arrowRight", full = true, order = 2, parent = m.body,
        onClick = function() doSubmit() end })

    if activeKeyFlowUrl ~= "" then
        UIK.Button({ text = "Get key", icon = "external", variant = "secondary", full = true, order = 3, parent = m.body,
            onClick = function(b)
                local copied = UIK.copy(activeKeyFlowUrl)
                UIK.open(activeKeyFlowUrl)
                b.flash(copied and "Link copied" or "Opened in browser", "check", nil, 2.5)
                status.Text = copied and "Finish the checkpoints in your browser, then paste the key here"
                    or ("Finish the checkpoints: " .. activeKeyFlowUrl)
            end })
    end
    status = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 4, parent = m.body })

    if DISCORD_INVITE ~= "" then
        m.addAction({ icon = "discord", order = 1, color = UIK.T.discord, onClick = function()
            local copied = UIK.copy(DISCORD_INVITE)
            UIK.open(DISCORD_INVITE)
            if copied then
                UIK.Toast({ tone = "success", title = "Discord invite copied", text = (DISCORD_INVITE:gsub("^https?://", "")), parentGui = parentGui, duration = 3 })
            end
        end })
    end
    m.show()
end)
lpMark("loader ready")
local runnerKeyRenewals = 0
 
 
 
 
 
local authSigRetries = 0
local tryConnect
tryConnect = (function(isInternalReconnect)
    if not isCurrentSession() then
        return nil, true, "SUPERSEDED"
    end
    __lpAt = 0 or 0
    local currentKeyCode = getProvidedKey()
    lpMark("connecting")
    local success, response, retryAfter, rejectMsg
    local pre = AUTH.pre
    AUTH.pre = nil
    if pre then
        if not pre.done then
            pre.waiter = coroutine.running()
            coroutine.yield()
        end
        success, response, retryAfter, rejectMsg = pre.r[1], pre.r[2], pre.r[3], pre.r[4]
        LP_NET.netMs = LP_NET.netMs + pre.ms
        if not success and type(response) == "string" and response:find("NETWORK_ERROR", 1, true) then
             
             
             
            task.wait(0.4)
            if not isCurrentSession() then return nil, true, "SUPERSEDED" end
            local retryStartedAt = os.clock()
            success, response, retryAfter, rejectMsg = makeRequest(HOST_URL .. "/api/auth/token", AUTH.body(currentKeyCode, isInternalReconnect), isInternalReconnect)
            LP_NET.netMs = LP_NET.netMs + (os.clock() - retryStartedAt) * 1000
        end
    else
        local reqStartedAt = os.clock()
        success, response, retryAfter, rejectMsg = makeRequest(HOST_URL .. "/api/auth/token", AUTH.body(currentKeyCode, isInternalReconnect), isInternalReconnect)
        LP_NET.netMs = LP_NET.netMs + (os.clock() - reqStartedAt) * 1000
    end
    LP_NET.tries = LP_NET.tries + 1
    if success then LP_NET.rlStreak = 0 end
    if not success then
        if response == "RATE_LIMITED" then
            LP_NET.rlStreak = (LP_NET.rlStreak or 0) + 1
            local waitTime = math.floor((retryAfter or 15) + math.random() * 3 + math.min((LP_NET.rlStreak - 1) * 2, 20) + 0.5)
            lastConnectFailure = "rate limited by the server (HTTP 429)"
            LP_NET.lastFailWs = false
            LP_NET.note("auth: rate limited, waiting " .. waitTime .. "s")
            waitWithCountdown(waitTime)
            return nil, false, "SHED"
        elseif response == "WRONG_GAME" or response == "GAME_RESTRICTED" then
             
             
            reconnectDisabled = true
            runnerWarn(rejectMsg or "Wrong game - this script is locked to a different game", true)
            return nil, true, nil
        elseif response == "EXECUTOR_RESTRICTED" then
            reconnectDisabled = true
            runnerWarn(rejectMsg or "Your executor is not approved for this script. Your account is NOT suspended - the script owner only allows specific executors.", true)
            return nil, true, nil
        elseif response and response:find("SUPERSEDED", 1, true) then
            reconnectDisabled = true
            return nil, true, "SUPERSEDED"
        elseif response and (response:find("KEY_REQUIRED") or response:find("Key Required")) then
            local providedKey = getProvidedKey()
            local serverKeyFlowUrl = nil
            pcall(function()
                local data = HttpService:JSONDecode((tostring(response):gsub("^BANNED:", "")))
                if data and data.keyFlowUrl then
                    serverKeyFlowUrl = data.keyFlowUrl
                end
            end)
            local hasKeyFlow = (serverKeyFlowUrl ~= nil and serverKeyFlowUrl ~= "") or (KEY_FLOW_URL ~= "" and KEY_FLOW_URL ~= "{{KEY_FLOW_URL}}")
            
             
             
            if providedKey == "" and (PROMPT_FOR_KEY or hasKeyFlow) and not isKeyPromptClosed then
                local enteredKey
                local done = false
                showKeyPromptPanel(function(k)
                    enteredKey = k
                    done = true
                end, serverKeyFlowUrl)
                local keyPromptAt = os.clock()
                local promptDeadline = os.clock() + 900
                LP_NET.keyPromptOpen = true
                while not done and isCurrentSession() and os.clock() < promptDeadline do task.wait(0.1) end
                LP_NET.keyPromptOpen = false
                LP_NET.keyMs = LP_NET.keyMs + (os.clock() - keyPromptAt) * 1000
                
                if enteredKey and enteredKey ~= "" then
                    do local _ge = safeGenv(); if _ge then _ge.script_key = enteredKey end end
                    if _G then _G.script_key = enteredKey end
                    local ok, fatal, reason = tryConnect(isInternalReconnect)
                     
                     
                     
                    if not ok and fatal then
                        local _ge2 = safeGenv()
                        if _ge2 and _ge2.script_key == enteredKey then _ge2.script_key = nil end
                        if _G and _G.script_key == enteredKey then _G.script_key = nil end
                    end
                    return ok, fatal, reason
                end
            end

            local msg
            if providedKey == "" then
                msg = "No key set. Use: script_key = \"YOUR_KEY\" then re-execute."
            else
                local serverMsg = ""
                pcall(function()
                    local data = HttpService:JSONDecode((tostring(response):gsub("^BANNED:", "")))
                    if data and (data.message or data.error) then serverMsg = data.message or data.error end
                end)
                msg = "Invalid key: \"" .. providedKey .. "\". " .. (serverMsg ~= "" and serverMsg or "Key not recognised.")
            end
            if BAD_KEY_INVITE and DISCORD_INVITE ~= "" then
                local copied = false
                pcall(function()
                    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
                    if clip then
                        copied = pcall(clip, DISCORD_INVITE)
                    end
                end)
                msg = msg .. " Get a key in our Discord: " .. DISCORD_INVITE .. (copied and " (copied to clipboard)" or "")
            end
            reconnectDisabled = true
            runnerWarn(msg, true)
            return nil, true, nil
        elseif response and type(response) == "string" and response:sub(1, 7) == "BANNED:" then
            local reason = "You are banned."
            pcall(function()
                local body = response:sub(8)
                local data = HttpService:JSONDecode(body)
                if data then reason = tostring(data.message or data.reason or data.error or "You are banned.") end
            end)
             
            reconnectDisabled = true
            runnerWarn(reason, true)
            return nil, true, reason
        elseif response:find("SERVER_ERROR", 1, true) then
            local serverDetail = response:gsub("^SERVER_ERROR ", "")
            lastConnectFailure = serverDetail
            LP_NET.lastFailWs = false
            LP_NET.note("auth: " .. serverDetail)
             
             
            LP_NET.srvErrStreak = (LP_NET.srvErrStreak or 0) + 1
            rotateApiHost()
            if LP_NET.srvErrStreak >= 3 or not serverDetail:find("restarting", 1, true) then
                LP_POLL.diag("network", serverDetail, "attempt " .. LP_NET.srvErrStreak, "auth")
            end
            return nil, false, "TRANSIENT"
        elseif response:find("NETWORK_ERROR", 1, true) then
            local netDetail = response:gsub("^NETWORK_ERROR ", "")
            lastConnectFailure = "network error (" .. netDetail .. ")"
            LP_NET.lastFailWs = false
            LP_NET.note("auth: network error " .. netDetail)
             
            LP_NET.netErrStreak = (LP_NET.netErrStreak or 0) + 1
            if LP_NET.netErrStreak >= 3 then LP_POLL.diag("network", netDetail, "attempt " .. LP_NET.netErrStreak, "auth") end
            rotateApiHost()
            return nil, false, "TRANSIENT"
        elseif response:find("Runner session expired", 1, true) and runnerKeyRenewals < 3 then
            runnerKeyRenewals = runnerKeyRenewals + 1
            if runnerKeyRenewals > 1 then task.wait(runnerKeyRenewals) end
            if not fetchRunnerKey(true) then return nil, true end
            return tryConnect(isInternalReconnect)
        elseif response:find("401", 1, true) and response:lower():find("signature", 1, true) and authSigRetries < 2 then
            authSigRetries = authSigRetries + 1
            LP_NET.note("auth: signature not accepted, retrying (" .. authSigRetries .. ")")
            task.wait(0.3 * authSigRetries)
            return tryConnect(isInternalReconnect)
        elseif response:find("401", 1, true) and response:lower():find("signature", 1, true) then
             
            runnerWarn("Couldn't verify your session. Please execute the script again in a moment.")
            return nil, true
        else
            runnerWarn("Auth failed: " .. tostring(response):gsub("%s+", " "):sub(1, 140))
            return nil, true
        end
    end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, response)
    if not ok or not data or not data.token then
        runnerWarn("Bad auth response: " .. tostring(response):gsub("%s+", " "):sub(1, 140))
        lastConnectFailure = "unexpected response from the server"
        LP_NET.lastFailWs = false
        LP_NET.note("auth: unexpected response " .. tostring(response):gsub("%s+", " "):sub(1, 80))
        return nil, false, "TRANSIENT"
    end
    runnerKeyRenewals = 0
    authSigRetries = 0
    LP_NET.srvErrStreak, LP_NET.netErrStreak = 0, 0
    LP_NET.spyAction = (data.spy == "stop" or data.spy == "kick") and data.spy or nil
    local spyActs = {}
    if type(data.spyActs) == "string" then
        for k, v in data.spyActs:gmatch("([a-z]+)=([a-z]+)") do
            if v == "stop" or v == "kick" or v == "log" then spyActs[k] = v end
        end
    end
    LP_NET.spyActs = spyActs
    LP_NET.spyLevel = data.spyLevel
    local spyOff = {}
    if type(data.spyOff) == "string" then
        for name in data.spyOff:gmatch("[a-z]+") do spyOff[name] = true end
    end
    LP_NET.spyOff = spyOff
    if type(data.fk) == "string" and data.fk ~= "" then
        FK.sk = data.fk
        if _LP_STORE then _LP_STORE.fk_keys = _LP_STORE.fk_keys or {}; _LP_STORE.fk_keys[SCRIPT_TAG] = FK.sk end
    end
    MY_LAST_CONNECT_ATTEMPT = os.clock()
    do local _ge = safeGenv(); if _ge then _ge._luaprotect_last_connect_attempt = MY_LAST_CONNECT_ATTEMPT end end
    __lpAt = 0 or 0
    local wsOpenedAt = os.clock()
    local usePoll = LP_POLL.active() or not LP_POLL.hasWsApi()
    local ws, openErr
    LP_NET.serverClose = nil
    if usePoll then ws, openErr = LP_POLL.open(data.token) else ws, openErr = openWebSocket(WS_URL .. "?token=" .. data.token) end
    LP_NET.netMs = LP_NET.netMs + (os.clock() - wsOpenedAt) * 1000
    if not ws and not usePoll then LP_POLL.noteWsFailure("WebSocket could not open: " .. tostring(openErr), true) end
    if not ws and usePoll then
        LP_POLL.noteOpenFailure(openErr)
        rotateApiHost()
    end
    if not ws then
        lastConnectFailure = (usePoll and "HTTPS fallback could not open: " or "WebSocket could not open: ") .. tostring(openErr or "unknown")
        LP_NET.lastFailWs = not usePoll
        LP_NET.note("auth ok; " .. lastConnectFailure)
        return nil, false, "TRANSIENT"
    end
    LP_NET.note("auth ok; " .. (usePoll and "HTTPS session" or "WebSocket") .. " open")
    LP_NET.connected = true
    LP_NET.connSeq = LP_NET.connSeq + 1
    local connSeq = LP_NET.connSeq
    LP_NET.asks, LP_NET.askAt, LP_NET.aliveAt = 0, 0, os.clock()
    LP_NET.gotFrame, LP_NET.held, LP_NET.resending = false, false, false
     
    LP_NET.ask = function(why)
        if LP_NET.scriptStarted then return true end
        if IS_TELEPORT_RECONNECT or connSeq ~= LP_NET.connSeq then return false end
        if LP_NET.asks > 0 and os.clock() - LP_NET.askAt < 3 then return true end
        if LP_NET.asks >= 2 then return LP_NET.redeliver < 2 end
        LP_NET.asks = LP_NET.asks + 1
        LP_NET.askAt = os.clock()
        LP_NET.aliveAt = LP_NET.askAt
        LP_NET.note("asked for the script again: " .. tostring(why))
        pcall(lpSendWs, ws, encodeJSON({ type = "script_request", reason = tostring(why) }))
        return true
    end
    if _LP_STORE then _LP_STORE.sockets[SCRIPT_TAG] = ws end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_ws = ws end end
        if GENV then GENV.sentinel_ws = ws end
    end
    connectionOpenedAt = os.clock()
    local lastReportedErrors = {}
    local function sendErrorReport(errMsg, stackTrace)
        local msgKey = tostring(errMsg)
        local now = os.time()
        if lastReportedErrors[msgKey] and (now - lastReportedErrors[msgKey]) < 3 then return end
        lastReportedErrors[msgKey] = now
        pcall(function()
            if ws then
                local reportStr = encodeJSON({ type = "script_report", level = "error", message = msgKey, stackTrace = tostring(stackTrace or "") })
                lpSendWs(ws, reportStr)
            end
        end)
    end
     
    LP_NET.spySent = {}
    LP_NET.reportSpy = function(strong, reason, enforced)
        if not reason or LP_NET.spySent[reason] then return end
        LP_NET.spySent[reason] = true
        local label, detail = "HTTP spy detected", reason:sub(6)
        if reason:sub(1, 4) == "dex:" then label, detail = "Dex explorer detected", reason:sub(5)
        elseif reason:sub(1, 5) == "rspy:" then label, detail = "Remote spy detected", reason:sub(6) end
        pcall(function()
            lpSendWs(ws, encodeJSON({ type = "tamper_detection", reason = reason, enforced = enforced, executor = tostring(executor) }))
            if strong then
                lpSendWs(ws, encodeJSON({ type = "script_report", level = "warn", message = label .. " (" .. detail .. ")", stackTrace = "executor " .. tostring(executor) }))
            end
        end)
    end
    local function sendPerfReport(totalMs, blockMs, scriptKb, run)
        if not ws then return end
        local m = LP_MARKS
        if not (m["connecting"] and m["connected"] and m["script downloaded"]) then return end
        local function r(v) return math.floor((tonumber(v) or 0) + 0.5) end
        local dev = {}
        pcall(function()
            local uis = LPX.svc("UserInputService")
            local touch, keyboard, gamepad = uis.TouchEnabled, uis.KeyboardEnabled, uis.GamepadEnabled
            if LPX.svc("GuiService"):IsTenFootInterface() or (gamepad and not keyboard and not touch) then dev.d = "console"
            elseif touch and not keyboard then dev.d = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X >= 900) and "tablet" or "mobile"
            elseif keyboard then dev.d = "pc"
            else dev.d = "other" end
        end)
        pcall(function() dev.mem = r(LPX.svc("Stats"):GetTotalMemoryUsageMb()) end)
        local tr = {}
        for i, e in ipairs(LP_TRACE) do tr[i] = e[1] .. "=" .. r(e[2]) end
        local payload = encodeJSON({
            type = "perf_report", v = 1, run = RUN_ID, rc = IS_TELEPORT_RECONNECT,
            t = r(totalMs), blk = r(blockMs), kb = scriptKb,
            ex = r(run.execMs), dn = run.done, st = r(run.stall), hz = run.hitches, mx = r(run.maxFrame), fp = r(run.fps),
            dc = r(run.decPre), dr = r(run.decRun), ob = r(run.obfMs),
            bl = r(run.base), se = r(run.settle), nt = LP_NET.tries, nm = r(LP_NET.netMs), kw = r(LP_NET.keyMs),
            m = { conn0 = r(m["connecting"]), conn1 = r(m["connected"]), dl = r(m["script downloaded"]) },
            dev = dev, tr = table.concat(tr, ";"),
        })
        lpSendWs(ws, payload)
    end
    local chunkState = nil
    local wsConnections = {}
    pcall(function()
        local scriptContext = LPX.svc("ScriptContext")
        local reported = 0
        local conn = scriptContext.Error:Connect(function(message, stackTrace, origin)
            if origin ~= nil then return end
            local text = tostring(message or "")
            if text == "" or text:find("[LuaProtect]", 1, true) then return end
            reported = reported + 1
            if reported > 25 then return end
            sendErrorReport(text, tostring(stackTrace or ""))
        end)
        if conn then table.insert(wsConnections, conn) end
    end)
    local function bindSignal(signalName, altName, handler)
        pcall(function()
            local sig = ws[signalName] or ws[altName]
            if sig and (typeof(sig) == "RBXScriptSignal" or sig.Connect) then
                local conn = sig:Connect(handler)
                if conn then table.insert(wsConnections, conn) end
            end
        end)
        pcall(function()
            if not ws[signalName] and not ws[altName] then ws[signalName] = handler; ws[altName] = handler end
        end)
    end
    local _undecryptableReported = false
    local frameDiag = ""  
    lpMark("connected")
    LP_COMPILER.stale = function() return not isCurrentSession() end
    local function executeScriptPayload(decryptedOrErr)
        AUTH.rxAt = os.clock()  
        lpMark("script downloaded")
        if decryptedOrErr:sub(1, 3) == "\239\187\191" then
            decryptedOrErr = decryptedOrErr:sub(4)
        end
        if decryptedOrErr:find("--[=[ ", 1, true) then
            decryptedOrErr = decryptedOrErr:gsub("%-%-%[=%[ [^%]]*%]=%]", function(comment)
                return (comment:gsub("\239\187\191", ""):gsub("\226\128[\139-\143]", ""))
            end)
        end
        if decryptedOrErr:sub(1, 2) ~= "--" then
            if decryptedOrErr:sub(1, 1) == "{" then return end
            if not _undecryptableReported then
                _undecryptableReported = true
                if not LP_NET.ask("bad payload") then runnerWarn("Error: received a payload that could not be decrypted; please re-execute the script.", true) end
                sendErrorReport("Undecryptable payload (session key mismatch" .. (isEnvironmentTampered and ", environment flagged as tampered" or "") .. ", executor " .. tostring(executor) .. ")" .. frameDiag, "")
            end
            return
        end
        local isKickPayload = decryptedOrErr:sub(1, 21) == "-- [LuaProtect Kick]\n"
        if isKickPayload then
            if not isCurrentSession() then return end
            local kickFn, kickErr = lpCompileChunk(decryptedOrErr)
            if not kickFn then
                runnerWarn("Kick payload error: " .. tostring(kickErr))
                return
            end
             
             
            reconnectDisabled = true
            pcall(kickFn)
            closeWebSocket(ws)
            return
        end
        if not isCurrentSession() then return end
         
         
        if connSeq ~= LP_NET.connSeq then return end
        if LP_NET.resending and LP_NET.scriptStarted then return end
        local executedStore = (_LP_STORE and _LP_STORE.executed[SCRIPT_TAG])
        if not executedStore and SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            executedStore = (_ge and _ge._luaprotect_executed) or (GENV and GENV._luaprotect_executed)
        end
        if not executedStore then
            executedStore = {}
            if _LP_STORE then _LP_STORE.executed[SCRIPT_TAG] = executedStore end
            if SCRIPT_TAG == "default" then
                local _ge = safeGenv()
                if _ge then _ge._luaprotect_executed = executedStore else GENV._luaprotect_executed = executedStore end
            end
        end
        if not isCurrentSession() then return end
        local dedupKey = tostring(#decryptedOrErr) .. ":" .. decryptedOrErr:sub(1, 256) .. decryptedOrErr:sub(-256)
        if executedStore[dedupKey] then
            runnerWarn("Script already executed in this session; skipping duplicate execution", true)
            return
        end
        local storeCount = 0
        for _ in pairs(executedStore) do storeCount = storeCount + 1 end
        if storeCount > 16 then
            for key in pairs(executedStore) do executedStore[key] = nil end
        end
        executedStore[dedupKey] = true
        LP_NET.scriptStarted = true
        local isBlockedNotice = decryptedOrErr:sub(1, 23) == "-- [LuaProtect Blocked]"
        local tampered, tamperReason = false, nil
        if not isLowSyncExecutor then tampered, tamperReason = detectTamper() end
         
         
         
        if not tampered then
            local wrapped, wrapReason = compilerIsWrapped()
            if wrapped then
                if not lpNccReported then
                    lpNccReported = true
                    pcall(function()
                        if ws then
                            lpSendWs(ws, encodeJSON({ type = "tamper_detection", reason = tostring(wrapReason), executor = tostring(executor) }))
                        end
                    end)
                end
                if LP_NCC_ENFORCE then tampered, tamperReason = true, wrapReason end
            end
        end
        if not tampered then
            local okH, hookedWhy = pcall(LP_NET.compileHooked)
            if okH and hookedWhy then
                local stop = LP_NET.spyAction ~= nil and LP_NET.spyLevel ~= "loose"
                if not lpNccReported then
                    lpNccReported = true
                    pcall(function()
                        if ws then
                            lpSendWs(ws, encodeJSON({ type = "tamper_detection", reason = hookedWhy, enforced = stop, executor = tostring(executor) }))
                        end
                    end)
                end
                if stop then tampered, tamperReason = true, hookedWhy end
            end
        end
        if tampered then
            runnerWarn("Error: the script was not started because your executor (" .. tostring(executor) .. ") looks like it hooks loadstring. Use a different executor, or tell the script owner if you think this is wrong.", true)
            pcall(function()
                sendErrorReport(
                    "Tamper detected: compile primitive hooked",
                    "reason=" .. tostring(tamperReason) .. " executor=" .. tostring(executor)
                )
            end)
            return
        end
        if not isBlockedNotice then
            local okSpy, _, spyReason = pcall(LP_NET.httpSpy)
            if okSpy and spyReason then
                local spyFound = LP_NET.spyCounts(spyReason)
                local spyAct = spyFound and LP_NET.actionFor("http") or nil
                local stop = spyAct ~= nil
                LP_NET.reportSpy(spyFound, spyReason, stop)
                if stop then
                    local text = "The script was not started because an HTTP spy was found. Close it, rejoin and execute the script again."
                    runnerWarn(text, true)
                    if spyAct == "kick" then
                        task.wait(0.5)  
                        pcall(function() LPX.svc("Players").LocalPlayer:Kick(text) end)
                    end
                    return
                end
            end
            local okTool, _, toolReason = pcall(LP_NET.toolSpy)
            if okTool and toolReason then
                local toolFound = LP_NET.toolCounts(toolReason)
                local toolKind = toolReason:sub(1, 4) == "dex" and "dex" or "remote"
                local toolAct = toolFound and LP_NET.actionFor(toolKind) or nil
                local stop = toolAct ~= nil
                LP_NET.reportSpy(toolFound, toolReason, stop)
                if stop then
                    local what = toolReason:sub(1, 4) == "dex:" and "a Dex explorer" or "a remote spy"
                    local text = "The script was not started because " .. what .. " was found. Close it, rejoin and execute the script again."
                    runnerWarn(text, true)
                    if toolAct == "kick" then
                        task.wait(0.5)  
                        pcall(function() LPX.svc("Players").LocalPlayer:Kick(text) end)
                    end
                    return
                end
            end
             
             
            task.spawn(function()
                local function checkLater()
                    if not isCurrentSession() then return true end
                    local okT, _, tReason = pcall(LP_NET.toolSpy)
                    if okT and tReason then
                        local strong = LP_NET.toolCounts(tReason)
                        local toolKind = tReason:sub(1, 4) == "dex" and "dex" or "remote"
                        local kick = strong and LP_NET.actionFor(toolKind) == "kick"
                        LP_NET.reportSpy(strong, tReason, kick)
                        if kick then
                            task.wait(0.5)
                            local what = tReason:sub(1, 4) == "dex:" and "A Dex explorer" or "A remote spy"
                            pcall(function() LPX.svc("Players").LocalPlayer:Kick(what .. " was found. Close it, rejoin and execute the script again.") end)
                        end
                        if strong then return true end
                    end
                    local ok, _, reason = pcall(LP_NET.httpSpy)
                    if ok and reason then
                        local strong = LP_NET.spyCounts(reason)
                        local kick = strong and LP_NET.actionFor("http") == "kick"
                        LP_NET.reportSpy(strong, reason, kick)
                        if kick then
                            task.wait(0.5)
                            pcall(function() LPX.svc("Players").LocalPlayer:Kick("An HTTP spy was found. Close it, rejoin and execute the script again.") end)
                        end
                        if strong then return true end
                    end
                    return false
                end
                for _, seconds in ipairs({ 10, 20, 30, 60, 120, 300 }) do
                    task.wait(seconds)
                    if checkLater() then return end
                end
                while isCurrentSession() do
                    task.wait(300)
                    if checkLater() then return end
                end
            end)
        end
        local compileGate = (function()
            local ok, g = pcall(function() return (getgenv and getgenv()) or GENV end)
            if not ok or type(g) ~= "table" then return nil end
            if type(g._lp_compile) ~= "table" then g._lp_compile = { at = 0 } end
            return g._lp_compile
        end)()
        if compileGate then
            local waitedFor = os.clock()
            while compileGate.busy and os.clock() - compileGate.at < 20 and os.clock() - waitedFor < 30 do task.wait(0.05) end
            compileGate.busy = true
            compileGate.at = os.clock()
        end
        local chunkName = "=" .. tostring(SCRIPT_NAME ~= "" and SCRIPT_NAME or "LuaProtect")
        local fn, err
        local offJob = lpCompileOffSandbox(decryptedOrErr, chunkName)
        if offJob then
            if offJob.ok and type(offJob.fn) == "function" then fn, err = offJob.fn, nil
            else fn, err = nil, tostring(offJob.ok and offJob.err or offJob.fn) end
        else
            fn, err = lpCompileChunk(decryptedOrErr, chunkName)
        end
        if compileGate then
            task.wait()
            compileGate.busy = false
        end
        if not isCurrentSession() then return end
        if not fn then
            runnerWarn("Loadstring error: " .. tostring(err), true)
            sendErrorReport("Loadstring compilation error: " .. tostring(err), debug and debug.traceback and debug.traceback() or "")
            return
        end
        lpMark("script loaded")
        LPS.expose()
        local perfRun = nil
        if not isBlockedNotice and not LP_PERF_SENT then
            LP_PERF_SENT = true
            local startedAt = os.clock()
            local totalMs, scriptKb, sent = (startedAt - LP_T0) * 1000, math.floor(#decryptedOrErr / 1024), false
            local base = 17
            if LP_FRAMES.n >= 30 then
                local seen, half = 0, LP_FRAMES.n / 2
                for bucket = 0, 100 do
                    seen = seen + (LP_FRAMES.base[bucket] or 0)
                    if seen >= half then base = math.max(8, bucket * 2 + 1) break end
                end
            end
            local slowAt, hitchAt = math.max(34, base * 1.6), math.max(100, base * 3)
            perfRun = { execMs = 0, done = false, stall = 0, hitches = 0, maxFrame = 0, fps = 0, base = base, settle = 0,
                decPre = LP_DEC.ms, decRun = 0, obfMs = 0 }
            local frames, lastSlowAt, firstGap = 0, nil, nil
            local removingConn = nil
            local function report()
                if sent then return end
                sent = true
                if removingConn then pcall(function() removingConn:Disconnect() end); removingConn = nil end
                LP_FRAMES.win = nil
                if LP_FRAMES.conn then pcall(function() LP_FRAMES.conn:Disconnect() end) end
                local seconds = math.max(0.001, os.clock() - startedAt)
                perfRun.fps = frames / seconds
                if lastSlowAt then perfRun.settle = (lastSlowAt - startedAt) * 1000 end
                if not perfRun.done then
                    perfRun.execMs = seconds * 1000
                    perfRun.decRun = LP_DEC.ms - perfRun.decPre
                end
                pcall(sendPerfReport, totalMs, (firstGap or seconds) * 1000, scriptKb, perfRun)
            end
            LP_FRAMES.win = function(dt, now)
                frames = frames + 1
                if not firstGap then
                    firstGap = now - startedAt
                    dt = firstGap * 1000
                end
                if dt > slowAt then
                    perfRun.stall = perfRun.stall + (dt - base)
                    lastSlowAt = now
                end
                if dt >= hitchAt then perfRun.hitches = perfRun.hitches + 1 end
                if dt > perfRun.maxFrame then perfRun.maxFrame = dt end
            end
            pcall(task.delay, 30, report)
            task.spawn(function()
                while not sent do
                    task.wait(1)
                    if not isCurrentSession() then
                        sent = true
                        LP_FRAMES.win = nil
                        if removingConn then pcall(function() removingConn:Disconnect() end); removingConn = nil end
                        break
                    end
                end
            end)
            pcall(function()
                removingConn = Players.PlayerRemoving:Connect(function(who) if who == LocalPlayer then report() end end)
            end)
            perfRun.startedAt = startedAt
        end
        local bcTimestamp = tostring(os.time())
        pcall(function()
            local serverTime = workspace:GetServerTimeNow()
            if serverTime and serverTime > 0 then bcTimestamp = tostring(math.floor(serverTime)) end
        end)
        local bcChars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        local bcNonceParts = {}
        pcall(function()
            local rng = Random.new()
            for _ = 1, 16 do
                local idx = rng:NextInteger(1, #bcChars)
                table.insert(bcNonceParts, bcChars:sub(idx, idx))
            end
        end)
        local bcNonce = table.concat(bcNonceParts)
        local bcSigPayload = tostring(userId) .. "." .. tostring(hwid) .. "." .. bcTimestamp .. "." .. bcNonce .. "." .. "0" .. "." .. tostring(CURRENT_SESSION) .. "." .. tostring(RUN_ID)
        local bcSignature = sha256.hmac(SECRET_KEY, bcSigPayload)
         
        if offJob ~= nil and LP_COMPILER.needed == true then
            pcall(function() lpSendWs(ws, encodeJSON({ type = "runner_path", worker = true })) end)
        end
        local execHandler = function(err)
            local message = LP_NET.errorText(err)
            if debug and debug.traceback then
                local ok, trace = pcall(debug.traceback, message, 2)
                if ok and type(trace) == "string" and trace ~= "" then return LP_NET.scriptTrace(trace) end
            end
            return message
        end
         
         
         
         
        pcall(function() if getgenv then getgenv().__LP_FK = FK.get end end)
        pcall(function() if GENV then GENV.__LP_FK = FK.get end end)
        if not isBlockedNotice then
            pcall(function()
                LP_NET.learnWords(decryptedOrErr)
                local before = LP_NET.hookState()
                task.delay(5, function() pcall(LP_NET.learnHooks, before) end)
            end)
        end
        local execOk, execErr
        local runJob = offJob and lpRunOffSandbox(fn, execHandler, userId, hwid, SCRIPT_ID, RUNNER_ID, CURRENT_SESSION, RUN_ID, HOST_URL, bcTimestamp, bcNonce, bcSignature)
        if runJob then
            execOk, execErr = runJob.ok, runJob.err
        else
            execOk, execErr = xpcall(fn, execHandler, userId, hwid, SCRIPT_ID, RUNNER_ID, CURRENT_SESSION, RUN_ID, HOST_URL, bcTimestamp, bcNonce, bcSignature)
        end
        lpMark("script finished")
        pcall(task.delay, 1, LP_DEC.gc)
        if perfRun and perfRun.startedAt then
            perfRun.done = true
            perfRun.execMs = (os.clock() - perfRun.startedAt) * 1000
            perfRun.decRun = LP_DEC.ms - perfRun.decPre
            perfRun.obfMs = math.max(0, perfRun.execMs - perfRun.decRun)
        end
        if not isBlockedNotice then
            if not execOk then
                runnerWarn("Execution error: " .. tostring(execErr) .. "\nThis error comes from the script itself, so only its owner can fix it.")
                local missing = ""
                if tostring(execErr):find("call a nil value", 1, true) then
                    pcall(function()
                        local ge = safeGenv() or {}
                        local list = {}
                        for _, n in ipairs({ "getgenv", "getrenv", "getfenv", "setfenv", "loadstring", "newcclosure", "hookfunction",
                            "hookmetamethod", "checkcaller", "getgc", "getconnections", "getnamecallmethod", "setreadonly",
                            "request", "http_request", "getrawmetatable", "clonefunction", "cloneref", "gethui" }) do
                            if ge[n] == nil and rawget(_G, n) == nil and _G[n] == nil then list[#list + 1] = n end
                        end
                        missing = " | executor " .. tostring(executor) .. " lacks: " .. table.concat(list, ",")
                    end)
                end
                sendErrorReport(tostring(execErr) .. missing, "")
            else
            end
        end
    end
    local function frameLooksValid(text)
        if type(text) ~= "string" or text == "" then return false end
        local head = text:sub(1, 3)
        return head:sub(1, 2) == "--" or head:sub(1, 1) == "{" or head == "\239\187\191"
    end
    local V2 = { keys = {}, seen = {}, seenN = 0, WINDOW = 120000 * 1024 }  
    V2.decrypt = (function(frame, key)
        local k = V2.keys[key]
        if not k then
            k = { enc = FK.hexToBytes(sha256.hmac(key, "lp2enc|" .. data.token)), mac = sha256.hmac(key, "lp2mac|" .. data.token) }
            V2.keys[key] = k
        end
        local raw = FK.b64decode(string.sub(frame, 2))
        local n = #raw
        if n < 36 then return nil, "short" end
        local ctLen = n - 36
        local seq, nonce = string.sub(raw, 1, 8), string.sub(raw, 9, 20)
        local lenLE = string.char(ctLen % 256, math.floor(ctLen / 256) % 256, math.floor(ctLen / 65536) % 256, math.floor(ctLen / 16777216) % 256)
        local head = string.sub(raw, 21, 20 + math.min(ctLen, 8192))
        local tail = ""
        if ctLen > 8192 then tail = string.sub(raw, 21 + math.max(8192, ctLen - 4096), 20 + ctLen) end
        if string.sub(sha256.hmac(k.mac, "lp2f" .. seq .. nonce .. lenLE .. head .. tail), 1, 32) ~= FK.toHex(string.sub(raw, n - 15, n)) then
            return nil, "tag"
        end
        local s1, s2, s3, s4, s5, s6, s7, s8 = string.byte(seq, 1, 8)
        local seqNum = s1 + s2 * 256 + s3 * 65536 + s4 * 16777216 + (s5 + s6 * 256 + s7 * 65536 + s8 * 16777216) * 4294967296
        if V2.seen[seqNum] or seqNum + V2.WINDOW < (V2.max or 0) then return nil, "replay" end
        V2.seen[seqNum] = true
        V2.seenN = V2.seenN + 1
        if seqNum > (V2.max or 0) then V2.max = seqNum end
        if V2.seenN > 256 then
            local floor = V2.max - V2.WINDOW
            for sn in pairs(V2.seen) do
                if sn < floor then V2.seen[sn] = nil; V2.seenN = V2.seenN - 1 end
            end
        end
        return FK.chacha(k.enc, nonce, string.sub(raw, 1, 20 + ctLen), 20)
    end)
    local decryptFrameRaw
    local function decryptFrame(hex)
        local decT = os.clock()
        local a, b = decryptFrameRaw(hex)
        LP_DEC.ms = LP_DEC.ms + (os.clock() - decT) * 1000
        return a, b
    end
    decryptFrameRaw = function(hex)
        if string.byte(hex, 1) == 126 then
            local cands = { TOKEN_KEY or SECRET_KEY, SECRET_KEY, _PARENT_KEY, _CFG.RUNNER_KEY, data.key, _LP_STORE and _LP_STORE.keys[SCRIPT_TAG] or nil }
            local tried, why = {}, "tag"
            for i = 1, 6 do
                local k = cands[i]
                if type(k) == "string" and k ~= "" and not tried[k] then
                    tried[k] = true
                    local ok, text, err = pcall(V2.decrypt, hex, k)
                    if ok and text then
                        if k ~= (TOKEN_KEY or SECRET_KEY) then TOKEN_KEY = k end
                        if not V2.active then lpMark("transport v2 on"); end
                        V2.active = true
                        return true, text
                    end
                    why = ok and tostring(err) or tostring(text)
                    if why == "replay" then break end
                end
            end
            frameDiag = " [v2 frame " .. tostring(#hex) .. " chars rejected: " .. why .. "]"
            return false, "frame rejected (" .. why .. ")"
        end
        if V2.active then
            frameDiag = " [legacy frame refused on a sec2 session]"
            return false, "legacy frame refused"
        end
        local ok, text = pcall(decryptXOR, hex, data.token)
        if ok and frameLooksValid(text) then return ok, text end
        if #hex > 2000000 then return ok, text end
        local tried = { [tostring(TOKEN_KEY or SECRET_KEY)] = true }
        local candidates = { SECRET_KEY, _PARENT_KEY, _CFG.RUNNER_KEY, data.key, _LP_STORE and _LP_STORE.keys[SCRIPT_TAG] or nil }
        for i = 1, #candidates do
            local k = candidates[i]
            if type(k) == "string" and k ~= "" and not tried[k] then
                tried[k] = true
                local ok2, alt = pcall(decryptXORNative, hex, data.token .. k)
                if ok2 and frameLooksValid(alt) then
                    TOKEN_KEY = k
                    return ok2, alt
                end
            end
        end
        frameDiag = " [frame " .. tostring(#hex) .. " chars, starts " .. tostring(hex:sub(1, 12)) .. ", keys tried " .. tostring(#candidates) .. "]"
        return ok, text
    end
    LPS.send = function(msg)
        local req = encodeJSON(msg)
        lpSendWs(ws, req)
    end
    if next(LPS.subs) ~= nil then task.spawn(LPS.resubscribe) end
    BQ.send = function(broadcastId, text)
        local req = encodeJSON({ type = "broadcast_question", broadcastId = tostring(broadcastId), text = tostring(text):sub(1, 200) })
        lpSendWs(ws, req)
    end
    BP.send = function(broadcastId, option)
        local req = encodeJSON({ type = "broadcast_vote", broadcastId = tostring(broadcastId), option = tonumber(option) or 0 })
        lpSendWs(ws, req)
    end
        Feedback.send = function(rating, comment)
        lpSendWs(ws, encodeJSON({ type = "script_review", rating = tonumber(rating) or 0, comment = tostring(comment or ""):sub(1, 500) }))
    end
    Feedback.requestOffer = function()
        lpSendWs(ws, encodeJSON({ type = "review_offer" }))
    end
    CHAT.send = function(text)
        local req = encodeJSON({ type = "chat_send", text = tostring(text):sub(1, 400) })
        lpSendWs(ws, req)
    end
    CHAT.requestHistory = function()
        lpSendWs(ws, encodeJSON({ type = "chat_history" }))
    end
    FK.request = function(blockId)
        return lpSendWs(ws, encodeJSON({ type = "fk_request", id = tostring(blockId) }))
    end
    local function handleIncomingMessage(hexPayload)
        task.spawn(function()
            local __hmOk, __hmErr = pcall(function()
            local isPlain = hexPayload:sub(1, 1) == "{"
            local decOk, decryptedOrErr
            if isPlain then decOk, decryptedOrErr = true, hexPayload
            else decOk, decryptedOrErr = decryptFrame(hexPayload) end
            if not decOk then
                local started = false
                pcall(function() started = LP_NET.scriptStarted or (_LP_STORE and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil) end)
                if not started and not _undecryptableReported and not tostring(decryptedOrErr):find("replay", 1, true) then
                    _undecryptableReported = true
                    if not LP_NET.ask("bad frame") then runnerWarn("Error: received data from the server that could not be decrypted; please re-execute the script.", true) end
                    sendErrorReport("Undecryptable frame: " .. tostring(decryptedOrErr) .. frameDiag, "")
                end
                return
            end
            LP_NET.gotFrame = true
            if decryptedOrErr:sub(1, 1) == "{" then
                local parseOk, parsed = pcall(HttpService.JSONDecode, HttpService, decryptedOrErr)
                if isPlain and parseOk and type(parsed) == "table" and parsed.lp_event == "close_reason" then
                    LP_NET.serverClose = { code = tonumber(parsed.code), reason = tostring(parsed.reason or ""):sub(1, 160) }
                    return
                end
                if isPlain and not (parseOk and type(parsed) == "table" and (parsed.lp_chunk ~= nil or parsed.lp_event == "fk_blocks")) then return end
                if parseOk and type(parsed) == "table" and (parsed.lp_event == "superseded" or parsed.lp_event == "SUPERSEDED") then
                    reconnectDisabled = true
                    closeWebSocket(ws)
                    return
                end
                if not isPlain and parseOk and type(parsed) == "table" and parsed.lp_event == "script_status" then
                    LP_NET.aliveAt = os.clock()
                    if parsed.state == "resend" then LP_NET.resending = true
                    elseif parsed.state == "resent" then LP_NET.resending = false
                    elseif parsed.state == "reauth" and LP_NET.redeliverNow then LP_NET.redeliverNow() end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_link_required" then
                    LP_NET.held = true  
                    showDiscordLinkPanel(parsed, function(event)
                        local req = encodeJSON(event)
                        lpSendWs(ws, req)
                    end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "fk_blocks" then
                    LP_NET.aliveAt = os.clock()
                    if type(parsed.blocks) == "table" then
                        for bid, ent in pairs(parsed.blocks) do
                            if type(bid) == "string" and type(ent) == "table" and type(ent.b) == "string" and type(ent.w) == "string" then
                                ent.k = FK.sk
                                FK.ct[bid] = ent
                            end
                        end
                        lpMark("download complete")
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_link_error" then
                    showDiscordLinkError(parsed.message)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_linked" then
                    LP_NET.held, LP_NET.aliveAt = false, os.clock()
                    task.spawn(hideDiscordLinkPanel, true)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "admin_announcement" then
                    showAdminAnnouncement(parsed.title, parsed.message, parsed.duration, parsed.color, parsed.prefix, parsed.verified, parsed.ask, parsed.id, parsed.poll)
                    return
                end
                if parseOk and type(parsed) == "table" and (parsed.lp_event == "storage_result" or parsed.lp_event == "secure_result") then
                    local slot = LPS.pending[tostring(parsed.id)]
                    if slot then
                        slot.result = parsed
                        slot.done = true
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "session_result" then
                    local slot = LPS.pending[tostring(parsed.id)]
                    if slot then
                        slot.result = parsed
                        slot.done = true
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "storage_change" then
                    if LPS.dispatch then task.spawn(LPS.dispatch, parsed) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_history" then
                    task.spawn(function() pcall(CHAT.renderHistory, parsed.messages) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_message" then
                    task.spawn(function() pcall(CHAT.onOwnerMessage, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "review_result" then
                    task.spawn(function() pcall(Feedback.onResult, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "review_offer_result" then
                    task.spawn(function() pcall(Feedback.onOfferResult, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_result" then
                    pcall(CHAT.onSendResult, parsed.ok == true, parsed.message, parsed)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "question_result" then
                    if BQ.onResult then pcall(BQ.onResult, parsed.ok == true, parsed.message) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "poll_result" then
                    if BP.onResult then pcall(BP.onResult, parsed.ok == true, parsed.message, parsed.option, parsed.counts, parsed.total) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "integrity_challenge" then
                    task.spawn(function()
                        local nonce = tostring(parsed.nonce or "")
                        local seed = tostring(parsed.seed or "")
                        local tampered = false
                        local reason = ""
                        local canonicalPayload = nonce .. "." .. seed .. "." .. tostring(RUN_ID or "") .. "." .. tostring(CURRENT_SESSION or "") .. "." .. (tampered and "1" or "0")
                        local challengeKey = SECRET_KEY
                        if V2.active then challengeKey = sha256.hmac(SECRET_KEY, "lp2int|" .. data.token) end
                        local challengeSig = sha256.hmac(challengeKey, canonicalPayload)

                        local respPayload = encodeJSON({
                            event = ("integrity_response"),
                            timestamp = os.time(),
                            challengeResponse = challengeSig,
                            tampered = tampered,
                            reason = reason
                        })
                        pcall(function()
                            lpSendWs(ws, respPayload)
                        end)
                    end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_chunk then
                    AUTH.rxAt = os.clock()
                    if parsed.lp_chunk == "s" then
                        chunkState = { id = parsed.id, total = tonumber(parsed.total) or 0, len = tonumber(parsed.len) or 0, parts = {}, raw = (isPlain and parsed.raw == true) }
                    elseif parsed.lp_chunk == "d" and chunkState and parsed.id == chunkState.id then
                        local seq = tonumber(parsed.seq) or (#chunkState.parts + 1)
                        chunkState.parts[seq] = tostring(parsed.data or "")
                    elseif parsed.lp_chunk == "e" and chunkState and parsed.id == chunkState.id then
                        local full = table.concat(chunkState.parts)
                        local expectedLen = chunkState.len
                        local chunkRaw = chunkState.raw
                        chunkState = nil
                        if #full == expectedLen then
                            local decOkChunk, unencryptedScript
                            if chunkRaw then decOkChunk, unencryptedScript = true, full
                            else decOkChunk, unencryptedScript = decryptFrame(full) end
                            if chunkRaw and unencryptedScript:sub(1, 1) ~= "{" then decOkChunk = false; unencryptedScript = "raw payload is not an event" end
                            if decOkChunk and unencryptedScript:sub(1, 1) == "{" then
                                local evOk, ev = pcall(HttpService.JSONDecode, HttpService, unencryptedScript)
                                if evOk and type(ev) == "table" and ev.lp_event == "fk_blocks" and type(ev.blocks) == "table" then
                                    for bid, ent in pairs(ev.blocks) do
                                        if type(bid) == "string" and type(ent) == "table" and type(ent.b) == "string" and type(ent.w) == "string" then
                                            ent.k = FK.sk
                                            FK.ct[bid] = ent
                                        end
                                    end
                                    lpMark("download complete")
                                end
                                full = nil
                                unencryptedScript = nil
                                do end
                            elseif decOkChunk then
                                executeScriptPayload(unencryptedScript)
                                full = nil
                                unencryptedScript = nil
                                do end
                            else
                                if not LP_NET.ask("bad download") then runnerWarn("Chunk decryption error: " .. tostring(unencryptedScript)) end
                                sendErrorReport("chunked script decryption failed: " .. tostring(unencryptedScript), "")
                            end
                        else
                            if not LP_NET.ask("incomplete download") then runnerWarn("Script download was incomplete; please re-execute the script.", true) end
                            sendErrorReport("chunked script reassembly failed (length mismatch)", "")
                        end
                    end
                    return
                end
            end
            executeScriptPayload(decryptedOrErr)
            hexPayload = nil
            decryptedOrErr = nil
            do end
            end)
            if not __hmOk then
                runnerWarn("Error: could not process data from the server (" .. tostring(__hmErr) .. "); please re-execute the script.", true)
                sendErrorReport("Frame handler error: " .. tostring(__hmErr) .. frameDiag, "")
            end
        end)
    end
    bindSignal("OnMessage", "onmessage", handleIncomingMessage)
    local closed = false
    local deadSends = 0
    local onDisconnectFn = nil
    hbThread = task.spawn(function()
        while ws and not closed do
            task.wait((30))
            if closed then break end
            if not isCurrentSession() then
                closeWebSocket(ws)
                break
            end
            local payload = encodeJSON({ event = "heartbeat", timestamp = os.time() })
            local sockClosed = false
            local sentOk = pcall(function()
                if not lpSendWs(ws, payload) then sockClosed = true end
            end)
            if sockClosed then break end  
            if sentOk then deadSends = 0
            else
                deadSends = deadSends + 1
                if deadSends >= 2 and onDisconnectFn then
                    task.spawn(onDisconnectFn)  
                    break
                end
            end
        end
    end)
    local function onDisconnect(code, reason)
        if closed then return end
        closed = true
        if connSeq == LP_NET.connSeq then LP_NET.connected = false end
        local _geDc = safeGenv()
        if _geDc and type(_geDc._luaprotect_last_connect_attempt) == "number" then
            local globalAttempt = _geDc._luaprotect_last_connect_attempt
            if globalAttempt ~= MY_LAST_CONNECT_ATTEMPT and (os.clock() - globalAttempt) < 3 then
                reconnectDisabled = true
            end
        end
        local closeCode = tonumber(code)
        local closeReason = type(reason) == "string" and reason or ""
        local function readCloseEvent(value)
            if type(value) ~= "table" and type(value) ~= "userdata" then return nil, nil end
            local eventCode, eventReason
            pcall(function()
                eventCode = tonumber(value.code or value.Code or value.statusCode or value.status or value.closeCode)
                eventReason = value.reason or value.Reason or value.message or value.Message
            end)
            return eventCode, eventReason and tostring(eventReason) or nil
        end
        local eventCode, eventReason = readCloseEvent(code)
        if eventCode then closeCode = eventCode end
        if eventReason and eventReason ~= "" then closeReason = eventReason end
        if not closeCode then
            local secondCode, secondReason = readCloseEvent(reason)
            closeCode = secondCode or tonumber(reason)
            if secondReason and secondReason ~= "" then closeReason = secondReason end
        end
         
        local sc = LP_NET.serverClose
        LP_NET.serverClose = nil
        if sc then
            if not closeCode then closeCode = sc.code end
            if closeReason == "" and sc.reason then closeReason = sc.reason end
        end
        local livedFor = connectionOpenedAt and (os.clock() - connectionOpenedAt) or 0
        local silentDrop = closeReason == "" and not closeCode
        if closeReason ~= "" then lastConnectFailure = closeReason elseif closeCode then lastConnectFailure = "closed by server (code " .. tostring(closeCode) .. ")"
        else lastConnectFailure = "connection dropped after " .. string.format("%.0f", livedFor) .. "s with no close code (executor WebSocket or network)" end
        LP_NET.lastFailWs = silentDrop or closeReason:find("transport error", 1, true) ~= nil
        LP_NET.note((usePoll and "HTTPS session" or "WebSocket") .. " closed after " .. string.format("%.0f", livedFor) .. "s: " .. lastConnectFailure .. (closeCode and (" [" .. tostring(closeCode) .. "]") or ""))
        if closeCode == 4008 or closeReason:find("Superseded", 1, true) then
            reconnectDisabled = true
        end
        if not usePoll then
            local lived = connectionOpenedAt and (os.clock() - connectionOpenedAt) or 0
            if closeReason:find("transport error", 1, true) or (silentDrop and lived < 5) then
                if lived < 5 then rotateWsHost() end
                LP_POLL.noteWsFailure((closeReason ~= "" and closeReason or "dropped with no close code") .. " (after " .. string.format("%.0f", lived) .. "s)")
            elseif lived >= 5 then
                LP_POLL.failStreak = 0
            end
        elseif closeReason:find("poll transport error", 1, true) then
            LP_POLL.diag("fallback_failed", closeReason, nil, "running")
        end
        if closeCode == 1012 or closeReason:find("Server restarting", 1, true) then
            lastFailWasTransient = true
        end
        lastCloseWasBusy = closeCode == 4013 or closeCode == 4029
            or closeReason:find("at capacity", 1, true) ~= nil
            or closeReason:find("Too many concurrent", 1, true) ~= nil
        if hbThread then task.cancel(hbThread) end
        chunkState = nil
        for _, conn in ipairs(wsConnections) do pcall(function() conn:Disconnect() end) end
        table.clear(wsConnections)
        closeWebSocket(ws)
        if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] == ws then _LP_STORE.sockets[SCRIPT_TAG] = nil end
        do local _ge = safeGenv(); if _ge and _ge.sentinel_ws == ws then _ge.sentinel_ws = nil end end
        if GENV and GENV.sentinel_ws == ws then GENV.sentinel_ws = nil end
        if GENV and GENV.sentinel_ws == ws then GENV.sentinel_ws = nil end
        if connectionOpenedAt then
            local livedSeconds = os.clock() - connectionOpenedAt
            if livedSeconds >= STABLE_CONNECTION_THRESHOLD_SECONDS then stableConnectionSeen = true end
            connectionOpenedAt = nil
        end
        local parts = {}
        if code ~= nil and type(code) == "number" then table.insert(parts, "code=" .. tostring(code)) end
        if code ~= nil and type(code) == "string" and code ~= "" then table.insert(parts, "code=" .. code) end
        if reason ~= nil and tostring(reason) ~= "" and type(reason) ~= "userdata" then table.insert(parts, "reason=" .. tostring(reason)) end
        local detail = (#parts > 0) and (" (" .. table.concat(parts, ", ") .. ")") or " (connection dropped, no close code)"
        if isCurrentSession() then
        end
    end
    onDisconnectFn = onDisconnect
    bindSignal("OnClose", "onclose", onDisconnect)
    local function handleIncomingError(err)
        onDisconnect()
    end
    bindSignal("OnError", "onerror", handleIncomingError)
     
     
     
    LP_NET.redeliverNow = function()
        if closed or LP_NET.scriptStarted or connSeq ~= LP_NET.connSeq then return end
        if LP_NET.redeliver >= 2 then
            LP_POLL.diag("gave_up", "Connected, but the script never arrived", table.concat(LP_NET.trail, " | "), "connect")
            runnerWarn("Connected, but the server never delivered the script. Re-execute it; if this keeps happening, tell the script owner.")
            return
        end
        LP_NET.redeliver = LP_NET.redeliver + 1
        LP_NET.connSeq = LP_NET.connSeq + 1  
        LP_NET.connected = false
        local overHttps = not usePoll and not LP_NET.gotFrame and LP_POLL.noteWsFailure("connected, but no frame arrived", true)
        LP_POLL.skipDelay = true
        runnerLog("The script has not arrived yet, connecting again" .. (overHttps and " over HTTPS" or ""))
         
        onDisconnect(nil, "script not delivered")
    end
    if not IS_TELEPORT_RECONNECT and not LP_NET.scriptStarted then
        task.spawn(function()
            local openedAt = os.clock()
            while not closed and not LP_NET.scriptStarted and connSeq == LP_NET.connSeq and isCurrentSession() and not reconnectDisabled do
                task.wait(1)
                local now = os.clock()
                if LP_NET.held then
                    openedAt, LP_NET.aliveAt = now, now
                elseif not LP_NET.scriptStarted and (now - math.max(LP_NET.aliveAt, AUTH.rxAt or 0) >= 7 or now - openedAt >= 240) then
                    if LP_NET.asks < 2 and now - openedAt < 240 then
                        LP_NET.ask("nothing arrived")
                    else
                        LP_NET.redeliverNow()
                        return
                    end
                end
            end
        end)
    end
    return ws, false
end)
local CONTINUOUS_SESSION = ((_CFG.CONTINUOUS_SESSION ~= nil and _CFG.CONTINUOUS_SESSION ~= "") and _CFG.CONTINUOUS_SESSION or "{{CONTINUOUS_SESSION}}") == "1"
local teleportHandoffRegistered = false
local function registerTeleportHandoff()
    if not CONTINUOUS_SESSION or teleportHandoffRegistered or not isCurrentSession() then return end
    teleportHandoffRegistered = true
    local lastWhy = nil
    for attempt = 1, 5 do
        local handoffOk, handoffBody, handoffRetry = makeRequest(HOST_URL .. "/api/runner-handoff", {
            userId = userId, hwid = hwid, scriptId = SCRIPT_ID,
            runnerId = RUNNER_ID, sessionId = CURRENT_SESSION, runId = RUN_ID,
        }, false)
        if handoffOk and handoffBody then
            local parsedOk, handoffData = pcall(HttpService.JSONDecode, HttpService, handoffBody)
            if parsedOk and handoffData and handoffData.token then
                local relaunchUrl = HOST_URL .. "/api/runner-reconnect/" .. SCRIPT_ID .. "?handoff=" .. tostring(handoffData.token)
                local relaunchChunk = string.format([[local u=%q for i=1,8 do local ok,s=pcall(function() return game:HttpGet(u) end) if ok and type(s)=="string" and #s>0 then local f=loadstring(s) if f then return f() end end task.wait(math.min(i*2,10)) end]], relaunchUrl)
                pcall(function()
                    if syn and syn.queue_on_teleport then syn.queue_on_teleport(relaunchChunk)
                    elseif queue_on_teleport then queue_on_teleport(relaunchChunk)
                    elseif krnl and krnl.queue_on_teleport then krnl.queue_on_teleport(relaunchChunk) end
                end)
                return
            end
        end
        lastWhy = tostring(handoffBody or "")
         
         
         
        if lastWhy == "SUPERSEDED" then
            teleportHandoffRegistered = false
            runnerLog("Teleport handoff not registered: SUPERSEDED")
            return
        end
        if lastWhy:sub(1, 7) == "BANNED:" then
            teleportHandoffRegistered = false
            if isCurrentSession() then
                runnerQuiet("Teleport handoff not registered: " .. lastWhy:sub(1, 120))
            end
            return
        end
        if attempt < 5 then
            if not isCurrentSession() then break end
            task.wait(math.max(attempt * 2, tonumber(handoffRetry) or 0))
        end
    end
    teleportHandoffRegistered = false
    if isCurrentSession() then
        runnerQuiet("Could not register continuous-session handoff: " .. tostring(lastWhy or "unknown"):sub(1, 120))
    end
end

task.spawn(function()
    local okGui, GuiService = pcall(function() return LPX.svc("GuiService") end)
    if not okGui or not GuiService then return end
    local function isKick(message)
        local m = tostring(message or ""):lower()
        if m == "" then return false end
        return m:find("idle", 1, true) ~= nil
            or m:find("kicked", 1, true) ~= nil
            or m:find("banned", 1, true) ~= nil
            or m:find("disconnected", 1, true) ~= nil
            or m:find("lost connection", 1, true) ~= nil
            or m:find("error code: 27", 1, true) ~= nil
            or m:find("error code: 26", 1, true) ~= nil
    end
    local function dropForKick(message)
        if reconnectDisabled then return end
        reconnectDisabled = true
        if hbThread then pcall(task.cancel, hbThread) end
        local sock = _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]
        if not sock and SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            sock = (_ge and _ge.sentinel_ws) or (GENV and GENV.sentinel_ws) or (GENV and GENV.sentinel_ws)
        end
        if sock then closeWebSocket(sock) end
        runnerQuiet("Left the game (" .. tostring(message) .. "); disconnected from LuaProtect")
    end
    pcall(function()
        local errConn
        errConn = GuiService.ErrorMessageChanged:Connect(function()
            if not isCurrentSession() then pcall(function() errConn:Disconnect() end) return end
            local message = ""
            pcall(function() message = GuiService:GetErrorMessage() end)
            if message == "" then pcall(function() message = GuiService.ErrorMessage end) end
            if isKick(message) then dropForKick(message) end
        end)
    end)
end)

 
 
task.spawn(function()
    local offline = 0
    while isCurrentSession() and not reconnectDisabled and not LP_NET.gaveUp and not LP_NET.scriptStarted and not IS_TELEPORT_RECONNECT do
        task.wait(5)
         
        if LP_NET.connected or LP_NET.keyPromptOpen then offline = 0 else offline = offline + 5 end
        if offline >= 120 then
            if not LP_NET.gaveUp then
                runnerWarn("Could not start the script. Check your connection, then re-execute it.")
            end
            return
        end
    end
end)

task.spawn(function()
  local __mainOk, __mainErr = pcall(function()
    local retries = 0
    local busyRetries = 0
    local shedRounds = 0
    local lastWasShed = false
    local recoveringFromStable = false
    local hasConnected = IS_TELEPORT_RECONNECT
    while isCurrentSession() do
        local activeWs = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
        if not activeWs and SCRIPT_TAG == "default" then
            activeWs = (safeGenv() and safeGenv().sentinel_ws)
                or (GENV and GENV.sentinel_ws)
                or (GENV and GENV.sentinel_ws)
        end
        if activeWs then
            task.wait(1)
        else
            if stableConnectionSeen then
                retries = 0
                stableConnectionSeen = false
                recoveringFromStable = true
            end
            local isInternalReconnect = hasConnected
            if isInternalReconnect and not IS_TELEPORT_RECONNECT and _LP_STORE then
                local ran = false
                pcall(function() ran = next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil end)
                isInternalReconnect = ran
            end
            local waitedBusy = false
            if lastCloseWasBusy then
                lastCloseWasBusy = false
                waitedBusy = true
                busyRetries = busyRetries + 1
                if busyRetries > MAX_BUSY_RETRIES then
                    runnerWarn("The server is busy and could not be reached after several attempts. Please re-execute the script in a minute.")
                    break
                end
                local delay = math.min(BUSY_MIN_DELAY * (2 ^ (busyRetries - 1)), 120)
                delay = delay * (0.75 + math.random() * 0.5) + math.random() * 5
                runnerQuiet("Server busy - retrying in " .. string.format("%.0f", delay) .. "s...")
                waitWithCountdown(delay)
            else
                retries = retries + 1
                if retries > ((recoveringFromStable or lastFailWasTransient) and MAX_RETRIES_AFTER_STABLE or MAX_RETRIES)
                    and not LP_POLL.active() and LP_POLL.requestFn() and not reconnectDisabled
                    and (LP_NET.lastFailWs or tostring(lastConnectFailure or ""):find("transport error", 1, true)) then
                    LP_POLL.failStreak = 1
                    LP_POLL.noteWsFailure()
                    retries = math.max(0, MAX_RETRIES - 1)
                end
                if retries > ((recoveringFromStable or lastFailWasTransient) and MAX_RETRIES_AFTER_STABLE or MAX_RETRIES) then
                    if not reconnectDisabled and isCurrentSession() then
                        local executorSupported = ((syn and syn.request) or request or http_request or (http and http.request)) ~= nil
                            and ((WebSocket and (WebSocket.connect or WebSocket.new)) or websocket or (syn and syn.websocket)) ~= nil
                        local scriptRan = false
                        pcall(function() scriptRan = _LP_STORE ~= nil and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil end)
                        LP_POLL.diag("gave_up", lastConnectFailure or "no attempt reached the server", "retries " .. tostring(retries) .. (scriptRan and ", script was running" or ", script not started")
                            .. (LP_POLL.active() and ", on HTTPS fallback" or "") .. " | " .. table.concat(LP_NET.trail, " | "), scriptRan and "running" or "connect")
                        if executorSupported and scriptRan then
                             
                             
                             
                             
                             
                            if not LP_NET.slowReconnectWarned then
                                LP_NET.slowReconnectWarned = true
                                runnerQuiet("Reconnecting to LuaProtect... the script keeps running.")
                            end
                            retries = MAX_RETRIES_AFTER_STABLE
                            recoveringFromStable = true
                            LP_NET.keepTrying = true
                        elseif executorSupported then
                            runnerWarn("Could not connect to the server. The script was not started; please re-execute it.")
                        else
                            runnerWarn("Your executor is missing features LuaProtect needs. Try a supported executor (Delta, Wave, Synapse, Krnl, Fluxus, Swift, Macsploit).", true)
                        end
                    end
                    if not LP_NET.keepTrying then LP_NET.gaveUp = true; break end
                    LP_NET.keepTrying = false
                end
            end
            if LP_POLL.skipDelay then
                LP_POLL.skipDelay = false
                retries = math.max(0, retries - 1)
            elseif lastWasShed then
                lastWasShed = false
            elseif not waitedBusy and (retries > 1 or hasConnected) then
                local delay
                if retries == 2 and not hasConnected then
                     
                     
                     
                    delay = 0.4 + math.random() * 0.6
                else
                    delay = math.max(1.5, math.min(BASE_DELAY * (2 ^ (retries - 1)), (lastFailWasTransient and not hasConnected) and 5 or MAX_DELAY))
                    delay = delay * (0.75 + math.random() * 0.5) + math.random() * 3
                end
                waitWithCountdown(delay)
            end
            if not isCurrentSession() then break end
            local ws, isRejected, failReason = tryConnect(isInternalReconnect)
            lastFailWasTransient = (not ws) and failReason == "TRANSIENT"
            if (not ws) and failReason == "SHED" then
                shedRounds = shedRounds + 1
                if shedRounds <= 60 then
                    retries = math.max(0, retries - 1)
                    lastWasShed = true
                end
            elseif ws then
                shedRounds = 0
            end
            if isRejected then break end
            if ws then
                hasConnected = true
                LP_NET.slowReconnectWarned = false
                registerTeleportHandoff()
                if SCRIPT_TAG == "default" then
                    local _ge = safeGenv()
                    if _ge then _ge.sentinel_auth_passed = true
                    elseif GENV then GENV.sentinel_auth_passed = true end
                end
            end
        end
    end
    local finalWs = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
    local _geFinal = safeGenv()
    if not finalWs and SCRIPT_TAG == "default" then
        finalWs = (_geFinal and _geFinal.sentinel_ws)
            or (GENV and GENV.sentinel_ws)
            or (GENV and GENV.sentinel_ws)
    end
    local isActive = false
    if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] == finalWs then isActive = true; _LP_STORE.sockets[SCRIPT_TAG] = nil end
    if _geFinal and _geFinal.sentinel_ws == finalWs then isActive = true; _geFinal.sentinel_ws = nil end
    if GENV and GENV.sentinel_ws == finalWs then isActive = true; GENV.sentinel_ws = nil end
    if GENV and GENV.sentinel_ws == finalWs then isActive = true; GENV.sentinel_ws = nil end
    if not reconnectDisabled and isActive then closeWebSocket(finalWs) end
    if hbThread then task.cancel(hbThread) end
  end)
   
  LP_NET.gaveUp = true
  if not __mainOk then
    runnerWarn("Internal error: " .. tostring(__mainErr) .. " - please re-execute the script.")
  end
end)
end, function(e) return e end)
if not __lpOk then __lpFatal(__lpErr, HOST_URL, SCRIPT_ID, _CFG and _CFG.RUNNER_RELEASE, executor) end
