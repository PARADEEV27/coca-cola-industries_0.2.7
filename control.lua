
-- Coca-Cola Industries
-- Factorio 2.1.x
-- Fixed deposits: create near spawn, never follow the player.

local PATCH_RADIUS = 7
local AMOUNT_PER_TILE = 2500
local RETRY_INTERVAL = 600
local TARGET_TILES = 90

local RESOURCE_CONFIG = {
  {
    name = "cci-sugarcane-patch",
    label = "sugarcane",
    offset_x = 12,
    offset_y = 0
  },
  {
    name = "cci-silica-sand-deposit",
    label = "silica sand",
    offset_x = -12,
    offset_y = 0
  }
}

local function log_cci(message)
  log("[Coca-Cola Industries] " .. message)
end

local function get_state(surface)
  storage.cci_deposit_state = storage.cci_deposit_state or {}
  storage.cci_deposit_state[surface.index] =
    storage.cci_deposit_state[surface.index] or {}

  return storage.cci_deposit_state[surface.index]
end

local function is_water(surface, position)
  local tile = surface.get_tile(position)
  return not tile or string.find(tile.name, "water", 1, true) ~= nil
end

local function count_patch(surface, resource_name, center)
  local found = surface.find_entities_filtered({
    name = resource_name,
    area = {
      {center.x - PATCH_RADIUS - 0.5, center.y - PATCH_RADIUS - 0.5},
      {center.x + PATCH_RADIUS + 0.5, center.y + PATCH_RADIUS + 0.5}
    }
  })

  return found and #found or 0
end

-- The center is stored permanently for this surface and resource.
-- It is never recalculated from the player's current position.
local function get_fixed_center(player, config)
  local surface = player.surface
  local state = get_state(surface)

  if state[config.name] and state[config.name].center then
    return state[config.name].center
  end

  local spawn = player.force.get_spawn_position(surface)

  local center = {
    x = math.floor(spawn.x + config.offset_x) + 0.5,
    y = math.floor(spawn.y + config.offset_y) + 0.5
  }

  state[config.name] = {
    center = center,
    complete = false
  }

  log_cci(
    "Fixed center for " .. config.label ..
    " set to " .. center.x .. ", " .. center.y
  )

  return center
end

local function create_patch(player, config)
  if not player or not player.valid then
    return
  end

  local surface = player.surface
  local state = get_state(surface)
  local center = get_fixed_center(player, config)
  local resource_state = state[config.name]

  if resource_state.complete then
    return
  end

  local before = count_patch(surface, config.name, center)

  -- If an existing deposit is already large enough, do nothing.
  if before >= TARGET_TILES then
    resource_state.complete = true
    log_cci(config.label .. ": existing deposit is sufficient.")
    return
  end

  local created = 0

  -- A fixed circular area. Retries only fill missing tiles here.
  for dx = -PATCH_RADIUS, PATCH_RADIUS do
    for dy = -PATCH_RADIUS, PATCH_RADIUS do
      if dx * dx + dy * dy <= PATCH_RADIUS * PATCH_RADIUS then
        local position = {
          x = center.x + dx,
          y = center.y + dy
        }

        if not is_water(surface, position) then
          local existing = surface.find_entities_filtered({
            name = config.name,
            position = position,
            radius = 0.2
          })

          if not existing or #existing == 0 then
            local can_place = surface.can_place_entity({
              name = config.name,
              position = position
            })

            if can_place then
              local entity = surface.create_entity({
                name = config.name,
                position = position,
                amount = AMOUNT_PER_TILE,
                raise_built = false
              })

              if entity and entity.valid then
                created = created + 1
              end
            end
          end
        end
      end
    end
  end

  local after = count_patch(surface, config.name, center)

  if after >= TARGET_TILES then
    resource_state.complete = true
  end

  log_cci(
    config.label ..
    ": tiles before=" .. before ..
    ", created=" .. created ..
    ", tiles after=" .. after ..
    ", complete=" .. tostring(resource_state.complete)
  )
end

local function ensure_deposits(player)
  if not player or not player.valid then
    return
  end

  for _, config in pairs(RESOURCE_CONFIG) do
    create_patch(player, config)
  end
end

local function ensure_all_players()
  for _, player in pairs(game.connected_players) do
    ensure_deposits(player)
  end
end

script.on_init(function()
  storage.cci_deposit_state = {}
  ensure_all_players()
end)

script.on_configuration_changed(function()
  storage.cci_deposit_state = storage.cci_deposit_state or {}
  ensure_all_players()
end)

script.on_event(defines.events.on_player_created, function(event)
  local player = game.get_player(event.player_index)
  ensure_deposits(player)
end)

-- Joining or moving does not relocate deposits.
script.on_event(defines.events.on_player_joined_game, function(event)
  local player = game.get_player(event.player_index)
  ensure_deposits(player)
end)

-- Retry only incomplete deposits at their saved fixed coordinates.
script.on_event(defines.events.on_tick, function(event)
  if event.tick % RETRY_INTERVAL ~= 0 then
    return
  end

  ensure_all_players()
end)
