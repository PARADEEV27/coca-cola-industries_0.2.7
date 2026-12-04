-- Coca-Cola Industries 0.2.7
-- Repeatedly verifies and creates test deposits near each player's position.
-- Works for new and existing saves. A missing deposit triggers another attempt.

local CHECK_INTERVAL = 120
local SEARCH_RADIUS = 36
local DEPOSIT_AMOUNT = 8000

local function log_cci(message)
  log("[Coca-Cola Industries] " .. message)
end

local function has_resource_near(surface, name, position)
  local found = surface.find_entities_filtered{
    name = name,
    area = {
      {position.x - SEARCH_RADIUS, position.y - SEARCH_RADIUS},
      {position.x + SEARCH_RADIUS, position.y + SEARCH_RADIUS}
    }
  }
  return found and #found > 0
end

local function find_land_position(surface, entity_name, origin, start_angle)
  -- Search rings around the player, trying many points and avoiding water/blocked tiles.
  for radius = 5, SEARCH_RADIUS, 3 do
    for step = 0, 23 do
      local angle = (step / 24) * math.pi * 2 + (start_angle or 0)
      local target = {
        x = origin.x + math.cos(angle) * radius,
        y = origin.y + math.sin(angle) * radius
      }
      local pos = surface.find_non_colliding_position(entity_name, target, 8, 1)
      if pos then
        local tile = surface.get_tile(pos)
        -- Do not query an unregistered collision layer. Detect water by tile name.
        -- find_non_colliding_position already checks the entity's collision mask.
        if tile then
          local tile_name = tile.name or ""
          local is_water = string.find(tile_name, "water", 1, true) ~= nil
          if not is_water then
            return pos
          end
        end
      end
    end
  end
  return nil
end

local function ensure_resource(player, resource_name, angle_offset)
  local surface = player.surface
  if has_resource_near(surface, resource_name, player.position) then
    return true
  end

  local pos = find_land_position(surface, resource_name, player.position, angle_offset)
  if not pos then
    log_cci("No valid land position found for " .. resource_name ..
      " near player " .. player.index .. "; will retry.")
    return false
  end

  local entity = surface.create_entity{
    name = resource_name,
    position = pos,
    amount = DEPOSIT_AMOUNT,
    raise_built = false
  }

  if entity and entity.valid then
    log_cci("Created " .. resource_name .. " at " ..
      math.floor(pos.x) .. "," .. math.floor(pos.y) ..
      " for player " .. player.index)
    return true
  end

  log_cci("Creation failed for " .. resource_name .. " near player " .. player.index ..
    "; will retry.")
  return false
end

local function ensure_test_deposits(player)
  if not player or not player.valid or not player.surface then return end
  -- Always inspect the map; do not trust a saved "done" flag from earlier broken versions.
  local sugar_ok = ensure_resource(player, "cci-sugarcane-patch", 0)
  local quartz_ok = ensure_resource(player, "cci-silica-sand-deposit", math.pi)
  if sugar_ok and quartz_ok then
    storage.cci_spawn_deposits = storage.cci_spawn_deposits or {}
    storage.cci_spawn_deposits[player.index] = true
  else
    storage.cci_spawn_deposits = storage.cci_spawn_deposits or {}
    storage.cci_spawn_deposits[player.index] = nil
  end
end

script.on_init(function()
  storage.cci_next_deposit_check = 0
  for _, player in pairs(game.players) do
    ensure_test_deposits(player)
  end
end)

script.on_configuration_changed(function()
  storage.cci_spawn_deposits = {}
  storage.cci_next_deposit_check = 0
  for _, player in pairs(game.players) do
    ensure_test_deposits(player)
  end
end)

script.on_event(defines.events.on_player_created, function(event)
  ensure_test_deposits(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_player_joined_game, function(event)
  ensure_test_deposits(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_tick, function(event)
  if event.tick % CHECK_INTERVAL ~= 0 then return end
  for _, player in pairs(game.connected_players) do
    ensure_test_deposits(player)
  end
end)
