local function check()
    if GetResourceState('qbx_core') ~= 'started' then
        print('[Durango] Qbox not running. Registry check skipped.')
        return
    end
    for _,name in ipairs({'saspdur','ucdur'}) do
    local ok, row = pcall(function()
        return exports.qbx_core:GetVehiclesByHash(joaat(name))
    end)
    if ok and type(row)=='table' and row.type=='automobile' then
        print(name..' Registry OK: automobile. Model not spawned.')
    else
        print(name..' STOP before /car. Check qbx_core/shared/vehicles.lua and restart the staging server. See QBOX.txt.')
    end
end
end
RegisterCommand('durregistry',function(src) if src==0 then check() end end,true)
AddEventHandler('onResourceStart',function(name)
    if name==GetCurrentResourceName() or name=='qbx_core' then SetTimeout(1500,check) end
end)

local last={}
RegisterNetEvent('agc_durango:setPattern', function(mode)
    local src=source
    if not DurangoValid(mode) then return end
    local now=GetGameTimer()
    if last[src] and ((now-last[src]) & 0xffffffff)<350 then return end
    last[src]=now
    local ped=GetPlayerPed(src)
    if ped==0 then return end
    local car=GetVehiclePedIsIn(ped,false)
    if car==0 or not DoesEntityExist(car) or not IsDurango(car)
        or GetPedInVehicleSeat(car,-1)~=ped then return end
    Entity(car).state:set(DurangoKey,mode,true)
    TriggerClientEvent('agc_durango:confirmed',src,mode)
end)
AddEventHandler('playerDropped',function() last[source]=nil end)

-- Tie manual lights to the requesting driver's session.
local manual={}
local cooldown={}
local function release(src)
    local v=manual[src]
    manual[src]=nil
    if v and DoesEntityExist(v) and IsDurango(v) then
        local control=Entity(v).state[DurangoSwitch]
        if type(control)=='table' and control.driver==src then
            Entity(v).state:set(DurangoSwitch,nil,true)
        end
    end
end
RegisterNetEvent('agc_durango:switch',function(value)
    local src=source
    if not DurangoSwitchValid(value) then return end
    local now=GetGameTimer()
    if cooldown[src] and ((now-cooldown[src]) & 0xffffffff)<150 then return end
    cooldown[src]=now
    local ped=GetPlayerPed(src)
    if ped==0 then return end
    local v=GetVehiclePedIsIn(ped,false)
    if v==0 or not DoesEntityExist(v) or not IsDurango(v)
        or GetPedInVehicleSeat(v,-1)~=ped then return end
    if manual[src]~=v then release(src) end
    local state=Entity(v).state
    if value=='auto' then
        state:set(DurangoSwitch,nil,true)
        manual[src]=nil
    else
        manual[src]=v
        if value~='off' and state[DurangoKey]=='off' then state:set(DurangoKey,'response',true) end
        state:set(DurangoSwitch,{driver=src,value=value},true)
    end
    TriggerClientEvent('agc_durango:switched',src,value)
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
