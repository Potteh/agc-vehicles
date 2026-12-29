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

-- Tie manual lights to the requesting driver's session.
local manual={}
local cooldown={}
local function release(src)
    local v=manual[src]
    manual[src]=nil
    if v and DoesEntityExist(v) and GetEntityModel(v)==joaat('agcsup') then
        local control=Entity(v).state[SaspSwitch]
        if type(control)=='table' and control.driver==src then
            Entity(v).state:set(SaspSwitch,nil,true)
        end
    end
end
RegisterNetEvent('agc_sasp:switch',function(value)
    local src=source
    if not SaspSwitchValid(value) then return end
    local now=GetGameTimer()
    if cooldown[src] and ((now-cooldown[src]) & 0xffffffff)<150 then return end
    cooldown[src]=now
    local ped=GetPlayerPed(src)
    if ped==0 then return end
    local v=GetVehiclePedIsIn(ped,false)
    if v==0 or not DoesEntityExist(v) or GetEntityModel(v)~=joaat('agcsup')
        or GetPedInVehicleSeat(v,-1)~=ped then return end
    if manual[src]~=v then release(src) end
    local state=Entity(v).state
    if value=='auto' then
        state:set(SaspSwitch,nil,true)
        manual[src]=nil
    else
        manual[src]=v
        if value~='off' and state[SaspKey]=='off' then state:set(SaspKey,'response',true) end
        state:set(SaspSwitch,{driver=src,value=value},true)
    end
    TriggerClientEvent('agc_sasp:switched',src,value)
end)
CreateThread(function()
    while true do
        Wait(500)
        for src,v in pairs(manual) do
            local ped=GetPlayerPed(src)
            if ped==0 or not DoesEntityExist(v) or GetPedInVehicleSeat(v,-1)~=ped then release(src) end
        end
    end
end)
AddEventHandler('playerDropped',function() release(source) cooldown[source]=nil end)
AddEventHandler('onResourceStop',function(name)
    if name==GetCurrentResourceName() then for src in pairs(manual) do release(src) end end
end)
