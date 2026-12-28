local function check()
    if GetResourceState('qbx_core') ~= 'started' then
        print('[agcsup] Qbox not running. Registry check skipped.')
        return
    end
    local ok, row = pcall(function()
        return exports.qbx_core:GetVehiclesByHash(joaat('agcsup'))
    end)
    if ok and type(row)=='table' and row.type=='automobile' then
        print('[agcsup] Registry OK: automobile. Model not spawned.')
    else
        print('[agcsup] STOP before /car. Check qbx_core/shared/vehicles.lua and restart the staging server. See QBOX.txt.')
    end
end
RegisterCommand('supregistry',function(src) if src==0 then check() end end,true)
AddEventHandler('onResourceStart',function(name)
    if name==GetCurrentResourceName() or name=='qbx_core' then SetTimeout(1500,check) end
end)

local last={}
RegisterNetEvent('agc_sasp:setPattern', function(mode)
    local src=source
    if not SaspValid(mode) then return end
    local now=GetGameTimer()
    if last[src] and ((now-last[src]) & 0xffffffff)<350 then return end
    last[src]=now
    local ped=GetPlayerPed(src)
    if ped==0 then return end
    local car=GetVehiclePedIsIn(ped,false)
    if car==0 or not DoesEntityExist(car) or GetEntityModel(car)~=joaat('agcsup')
        or GetPedInVehicleSeat(car,-1)~=ped then return end
    Entity(car).state:set(SaspKey,mode,true)
    TriggerClientEvent('agc_sasp:confirmed',src,mode)
end)
AddEventHandler('playerDropped',function() last[source]=nil end)
