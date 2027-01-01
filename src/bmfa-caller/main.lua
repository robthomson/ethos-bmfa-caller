-- Keep loadfile private to this script and its modules.
local loadfile, compileNext = loadfile, function() end
if system.compile and os.stat then
  loadfile, compileNext = assert(loadfile("bytecode.lua"))("SCRIPTS:/bmfa-caller/")
end
local function withCompiler(wakeup)
  if not wakeup then return end
  return function(...)
    compileNext()
    return wakeup(...)
  end
end

local lazy = assert(loadfile("lazy.lua"))()

local function create()
    return {
        discIdx    = 1,
        certIdx    = 1,
        mnvrIdx    = 0,
        trigSwitch = system.getSource({category=CATEGORY_SWITCH_POSITION, member=23}),
        rstSwitch  = system.getSource({category=CATEGORY_SWITCH_POSITION, member=29}),
        repSwitch  = system.getSource({category=CATEGORY_SWITCH_POSITION, member=26}),
        trigActive = false,
        rstActive  = false,
        repActive  = false,
    }
end

local widget = lazy.wrapModule(
    {
        key    = "bmfacal",
        name   = "BMFA Caller",
        create = create,
    },
    "widget_impl.lua",
    {"paint", "wakeup", "configure", "read", "write"}
)

local function init()
    widget.wakeup = withCompiler(widget.wakeup)
    system.registerWidget(widget)
end

return {init = init}
