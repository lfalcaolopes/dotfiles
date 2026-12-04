-- Workspaces por monitor (Omarchy 4.5+) com o atalho de antes.
--
-- O Omarchy 4.5 dá a cada monitor os seus próprios workspaces: Super + N vai
-- para o slot N do monitor focado, e cada monitor tem um bloco de ids (o
-- primeiro 1-10, o seguinte 11-20, ...). Ver
-- /usr/share/omarchy/default/hypr/monitor-workspaces.lua.
--
-- Aqui Super + 1-5 vai sempre para os slots 1-5 do monitor principal, e
-- Super + 6-0 para os slots 1-5 do outro monitor, de qualquer tela, como era
-- quando os workspaces eram globais (1-5 no principal, 6-10 no outro). Com um
-- monitor só, as teclas voltam ao padrão do Omarchy: slots 1-10 dele.
--
-- O monitor principal é o mesmo de monitors.lua. O "outro" é qualquer monitor
-- conectado que não seja ele: o GN246HL no desktop, o eDP-1 no notebook.

local paths = require("default.hypr.paths")

local PRIMARY = "Acer Technologies QG241Y P"
local PER_SCREEN = 5
local SLOTS = o.workspaces.slots

local M = {}

local function is_primary(description)
  return description ~= nil and description:sub(1, #PRIMARY) == PRIMARY
end

-- Em tempo de execução: o monitor e o slot do workspace lógico n (1-10).
local function target(n)
  local primary, other = nil, nil
  for _, monitor in ipairs(hl.get_monitors()) do
    if not monitor.is_mirror then
      if is_primary(monitor.description) then
        primary = primary or monitor
      elseif not other or monitor.id < other.id then
        other = monitor
      end
    end
  end

  if primary and other then
    if n <= PER_SCREEN then
      return primary, n
    end
    return other, n - PER_SCREEN
  end

  return hl.get_active_monitor(), n
end

-- Registra a expressão para o menu de atalhos conseguir repetir o bind.
local function action(fn, expression)
  o.bind_expressions[fn] = expression
  return fn
end

function M.focus(n)
  return action(function()
    local monitor, slot = target(n)
    if not monitor then
      return
    end

    -- Já visível no outro monitor: só focar a tela. Focar o workspace de novo
    -- faria o workspace_back_and_forth voltar para o anterior.
    local active = monitor.active_workspace
    if not monitor.focused and active and active.id == o.workspaces.workspace_id(monitor, slot) then
      hl.dispatch(hl.dsp.focus({ monitor = monitor.name }))
      return
    end

    o.workspaces.focus(slot, monitor.name)()
  end, "o.user_workspaces.focus(" .. n .. ")")
end

function M.move_window(n, follow)
  return action(function()
    local monitor, slot = target(n)
    local active = hl.get_active_monitor()
    local window = hl.get_active_window()
    if not monitor or not active or not window then
      return
    end

    -- No monitor focado, o módulo do Omarchy já cuida de tudo.
    if monitor.name == active.name then
      o.workspaces.move_window(slot, follow)()
      return
    end

    local id = o.workspaces.workspace_id(monitor, slot)
    hl.dispatch(hl.dsp.window.move({
      workspace = tostring(id),
      follow = follow ~= false,
      window = "address:" .. window.address,
    }))
  end, "o.user_workspaces.move_window(" .. n .. (follow == false and ", false" or "") .. ")")
end

-- Na carga da config: o bloco de cada monitor, do arquivo de estado que o
-- Omarchy mantém (bloco, conector se conectado, identidade). Regras de janela
-- precisam de um id fixo, então são calculadas daqui; recarregar a config
-- recalcula.
local blocks = {}
local primary_block, other_block = nil, nil

do
  local file = io.open(paths.state_home .. "/omarchy/monitor-workspaces", "r")
  if file then
    for line in file:lines() do
      local block, connector, identity = line:match("^(%d+)\t([^\t]*)\t(.+)$")
      if block then
        block = tonumber(block)
        blocks[#blocks + 1] = { block = block, identity = identity }
        if is_primary(identity) then
          primary_block = block
        elseif connector ~= "" and (not other_block or block < other_block) then
          other_block = block
        end
      end
    end
    file:close()
  end
end

-- O id do workspace lógico n, para regras de janela.
function M.id(n)
  if primary_block and other_block then
    if n <= PER_SCREEN then
      return primary_block * SLOTS + n
    end
    return other_block * SLOTS + n - PER_SCREEN
  end
  return n
end

-- Prende cada bloco ao seu monitor, para um workspace criado por regra de
-- janela nascer na tela certa em vez de na focada.
for _, entry in ipairs(blocks) do
  if not entry.identity:match(" #%d+$") then
    for slot = 1, SLOTS do
      hl.workspace_rule({
        workspace = tostring(entry.block * SLOTS + slot),
        monitor = "desc:" .. entry.identity,
      })
    end
  end
end

for n = 1, 10 do
  local key = "code:" .. tostring(n + 9)
  o.rebind("SUPER + " .. key, "Switch to workspace " .. n, M.focus(n))
  o.rebind("SUPER + SHIFT + " .. key, "Move window to workspace " .. n, M.move_window(n))
  o.rebind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. n, M.move_window(n, false))
end

o.user_workspaces = M

return M
