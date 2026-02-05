-- Server-side garage logic
local json = json

lib.callback.register('qbx_garage:getVehicles', function(src)
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return {} end

    return MySQL.query.await(
        'SELECT id, plate, state, impounded, impound_reason, vehicle FROM player_vehicles WHERE citizenid = ?',
        { Player.PlayerData.citizenid }
    )
end)

RegisterNetEvent('qbx_garage:spawnVehicle', function(id, garage)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local rows = MySQL.query.await('SELECT * FROM player_vehicles WHERE id = ? AND citizenid = ?', { id, Player.PlayerData.citizenid })
    if not rows or #rows == 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle not found', 'error')
        return
    end

    local vehicle = rows[1]
    if vehicle.state ~= 'stored' then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle is not stored', 'error')
        return
    end

    -- mark as out
    MySQL.update.await('UPDATE player_vehicles SET state = ? WHERE id = ?', { 'out', id })

    local vehicleData = {}
    if vehicle.vehicle and vehicle.vehicle ~= '' then
        local ok, parsed = pcall(json.decode, vehicle.vehicle)
        if ok and parsed then vehicleData = parsed end
    end

    local spawnPos = nil
    if garage and Config.Garages[garage] and Config.Garages[garage].spawn then
        local v = Config.Garages[garage].spawn
        spawnPos = { x = v.x or v[1], y = v.y or v[2], z = v.z or v[3], h = v[4] }
    end

    TriggerClientEvent('qbx_garage:client:spawnVehicle', src, vehicleData, spawnPos)
end)

RegisterNetEvent('qbx_garage:storeVehicle', function(plate)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local res = MySQL.update.await('UPDATE player_vehicles SET state = ? WHERE plate = ? AND citizenid = ?', { 'stored', plate, Player.PlayerData.citizenid })
    if res and res > 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle stored', 'success')
    else
        TriggerClientEvent('QBX:Notify', src, 'Could not store vehicle', 'error')
    end
end)

RegisterNetEvent('qbx_garage:registerVehicle', function(vehicleData)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local encoded = '{}'
    if vehicleData then
        local ok, enc = pcall(json.encode, vehicleData)
        if ok and enc then encoded = enc end
    end

    local res = MySQL.insert.await('INSERT INTO player_vehicles (citizenid, plate, vehicle, state) VALUES (?, ?, ?, ?)', { Player.PlayerData.citizenid, vehicleData.plate or 'UNKNOWN', encoded, 'stored' })
    if res and res > 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle registered to your garage', 'success')
    else
        TriggerClientEvent('QBX:Notify', src, 'Failed to register vehicle', 'error')
    end
end)

-- Permission helper: allow police or explicit admin metadata
local function canManageVehicle(player)
    if not player or not player.PlayerData then return false end
    local job = player.PlayerData.job and player.PlayerData.job.name
    if job == 'police' then return true end
    if player.PlayerData.metadata and player.PlayerData.metadata.isAdmin then return true end
    return false
end

-- Impound a vehicle (admin/police)
RegisterNetEvent('qbx_garage:impoundVehicle', function(plate, reason)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end
    if not canManageVehicle(Player) then
        TriggerClientEvent('QBX:Notify', src, 'No permission', 'error')
        return
    end

    local res = MySQL.update.await('UPDATE player_vehicles SET state = ?, impounded = 1, impound_reason = ? WHERE plate = ?', { 'impound', reason or 'impounded', plate })
    if res and res > 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle impounded', 'success')
    else
        TriggerClientEvent('QBX:Notify', src, 'Vehicle not found', 'error')
    end
end)

-- Transfer ownership of a vehicle to another citizenid
RegisterNetEvent('qbx_garage:transferVehicle', function(plate, targetCitizenid)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    -- only owner or admin can transfer
    local owner = MySQL.query.await('SELECT citizenid FROM player_vehicles WHERE plate = ?', { plate })
    if not owner or #owner == 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle not found', 'error')
        return
    end

    local isOwner = owner[1].citizenid == Player.PlayerData.citizenid
    if not isOwner and not canManageVehicle(Player) then
        TriggerClientEvent('QBX:Notify', src, 'No permission to transfer', 'error')
        return
    end

    local res = MySQL.update.await('UPDATE player_vehicles SET citizenid = ? WHERE plate = ?', { targetCitizenid, plate })
    if res and res > 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle transferred', 'success')
    else
        TriggerClientEvent('QBX:Notify', src, 'Transfer failed', 'error')
    end
end)

-- Preview: trigger client-side temporary spawn for preview
RegisterNetEvent('qbx_garage:previewVehicle', function(id, garage)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local rows = MySQL.query.await('SELECT vehicle FROM player_vehicles WHERE id = ? AND citizenid = ?', { id, Player.PlayerData.citizenid })
    if not rows or #rows == 0 then
        TriggerClientEvent('QBX:Notify', src, 'Vehicle not found', 'error')
        return
    end

    local vehicle = rows[1]
    local vehicleData = {}
    if vehicle.vehicle and vehicle.vehicle ~= '' then
        local ok, parsed = pcall(json.decode, vehicle.vehicle)
        if ok and parsed then vehicleData = parsed end
    end

    local spawnPos = nil
    if garage and Config.Garages[garage] and Config.Garages[garage].spawn then
        local v = Config.Garages[garage].spawn
        spawnPos = { x = v.x or v[1], y = v.y or v[2], z = v.z or v[3], h = v[4] }
    end

    TriggerClientEvent('qbx_garage:client:previewVehicle', src, vehicleData, spawnPos)
end)

