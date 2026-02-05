local function canAccess(garage)
    local Player = exports.qbx_core:GetPlayerData()
    if garage.type == 'public' then return true end
    if garage.type == 'job' then return Player.job.name == garage.job end
    if garage.type == 'shared' then return Player.gang.name == garage.gang end
end

RegisterNetEvent('qbx_garage:openUI', function(garage)
    if not canAccess(Config.Garages[garage]) then return end

    local vehicles = lib.callback.await('qbx_garage:getVehicles', false)

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        label = Config.Garages[garage].label,
        vehicles = vehicles,
        garage = garage
    })
end)


-- NUI callbacks (forward to server)
RegisterNUICallback('spawn', function(data, cb)
    if type(data) == 'table' then
        TriggerServerEvent('qbx_garage:spawnVehicle', data.id, data.garage)
    else
        TriggerServerEvent('qbx_garage:spawnVehicle', data, false)
    end
    cb(true)
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb(true)
end)

RegisterNetEvent('qbx_garage:client:spawnVehicle', function(vehicleData, spawnPos)
    SpawnGarageVehicle(vehicleData, spawnPos)
end)

function SpawnGarageVehicle(data, spawn)
    local model = nil
    if data and data.model then model = data.model end
    if not model then
        TriggerEvent('chat:addMessage', { args = { 'Garage', 'No vehicle model provided' } })
        return
    end

    local hash = GetHashKey(model)
    RequestModel(hash)
    local timeout = 1000
    while not HasModelLoaded(hash) and timeout > 0 do
        Wait(10)
        timeout = timeout - 1
    end

    local x, y, z, h = table.unpack({0,0,0,0})
    if spawn then x,y,z,h = spawn.x, spawn.y, spawn.z, spawn.h end
    local veh = CreateVehicle(hash, x, y, z, h or 0.0, true, false)
    if veh then
        SetVehicleNumberPlateText(veh, data.plate or 'GARAGE')
        SetEntityAsMissionEntity(veh, true, true)
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    end
end

-- Simple command to open a named garage: /opengarage <name>
RegisterCommand('opengarage', function(source, args)
    local name = args[1]
    if not name then print('Usage: /opengarage <name>') return end
    TriggerEvent('qbx_garage:openUI', name)
end)

-- Save the vehicle you're currently in to your garage (for testing): /savevehicle
RegisterCommand('savevehicle', function()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then print('You are not in a vehicle') return end
    local veh = GetVehiclePedIsIn(ped, false)
    local model = GetEntityModel(veh)
    local modelName = GetDisplayNameFromVehicleModel(model)
    local plate = GetVehicleNumberPlateText(veh)
    local vehicleData = { model = modelName, plate = plate }
    TriggerServerEvent('qbx_garage:registerVehicle', vehicleData)
end)

-- Stores the nearest vehicle by plate: /storeveh
RegisterCommand('storeveh', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, true)
    if veh == 0 then
        -- try to find nearest vehicle
        local pos = GetEntityCoords(ped)
        veh = GetClosestVehicle(pos.x, pos.y, pos.z, 5.0, 0, 70)
        if not veh or veh == 0 then print('No vehicle nearby') return end
    end
    local plate = GetVehicleNumberPlateText(veh)
    TriggerServerEvent('qbx_garage:storeVehicle', plate)
end)

-- Preview command: /previewveh <id> (preview a vehicle from your garage)
RegisterCommand('previewveh', function(_, args)
    local id = tonumber(args[1])
    if not id then print('Usage: /previewveh <vehicle id>') return end
    TriggerServerEvent('qbx_garage:previewVehicle', id, false)
end)

-- Impound command (for police/admin): /impound <plate> [reason]
RegisterCommand('impound', function(_, args)
    local plate = args[1]
    if not plate then print('Usage: /impound <plate> [reason]') return end
    local reason = args[2] or 'No reason'
    TriggerServerEvent('qbx_garage:impoundVehicle', plate, reason)
end)

-- Transfer command: /transferveh <plate> <citizenid>
RegisterCommand('transferveh', function(_, args)
    local plate = args[1]
    local target = args[2]
    if not plate or not target then print('Usage: /transferveh <plate> <citizenid>') return end
    TriggerServerEvent('qbx_garage:transferVehicle', plate, target)
end)

-- Client preview handler: spawn temporary ghost vehicle
RegisterNetEvent('qbx_garage:client:previewVehicle', function(vehicleData, spawnPos)
    local model = vehicleData and vehicleData.model
    if not model then
        TriggerEvent('chat:addMessage', { args = { 'Garage', 'No model to preview' } })
        return
    end

    local hash = GetHashKey(model)
    RequestModel(hash)
    local timeout = 1000
    while not HasModelLoaded(hash) and timeout > 0 do
        Wait(10)
        timeout = timeout - 1
    end

    local x, y, z, h = 0,0,0,0
    if spawnPos then x,y,z,h = spawnPos.x, spawnPos.y, spawnPos.z, spawnPos.h end
    local veh = CreateVehicle(hash, x, y, z, h or 0.0, false, false)
    if veh and veh ~= 0 then
        SetVehicleNumberPlateText(veh, vehicleData.plate or 'PREVIEW')
        SetEntityAlpha(veh, 170, false)
        SetEntityInvincible(veh, true)
        FreezeEntityPosition(veh, true)
        CreateThread(function()
            Wait(12000)
            if DoesEntityExist(veh) then
                DeleteEntity(veh)
            end
        end)
    end
end)
