local model=joaat('agcsup')
local sounds={}
local function driverCar()
    local ped=PlayerPedId()
    local v=GetVehiclePedIsIn(ped,false)
    if v~=0 and GetEntityModel(v)==model and GetPedInVehicleSeat(v,-1)==ped then return v end
end
function SaspControl(v)
    local data=Entity(v).state[SaspSwitch]
    if type(data)~='table' or not SaspSwitchValid(data.value) then return 'auto' end
    local ped=GetPedInVehicleSeat(v,-1)
    if ped==0 or not IsPedAPlayer(ped) then return 'auto' end
    local player=NetworkGetPlayerIndexFromPed(ped)
    if player<0 or GetPlayerServerId(player)~=data.driver then return 'auto' end
    return data.value
end
local function switch(value)
    local v=driverCar()
    if not v then return end
    if not value then value=SaspControl(v)=='on' and 'off' or 'on' end
    TriggerServerEvent('agc_sasp:switch',value)
end
RegisterCommand('supsiren',function() switch() end,false)
RegisterCommand('suplights',function(_,args)
    local v=driverCar()
    if not v then return end
    local mode=(args[1] or 'on'):lower()
    if mode=='on' then switch('silent')
    elseif mode=='auto' or mode=='off' then switch(mode)
    else print('[agcsup] /suplights on | off | auto') end
end,false)
RegisterCommand('suphorn',function()
    local v=driverCar()
    if v then StartVehicleHorn(v,400,joaat('HELDDOWN'),false) end
end,false)
RegisterKeyMapping('suphorn','SASP | Horn','keyboard','')
CreateThread(function()
    while true do
        local v=driverCar()
        if v then
            DisableControlAction(0,86,true)
            if IsDisabledControlJustPressed(0,86) and not IsPauseMenuActive() and not IsNuiFocused() then
                switch()
            end
        end
        Wait(v and 0 or 200)
    end
end)
local function stop(v)
    local id=sounds[v]
    if id then StopSound(id) ReleaseSoundId(id) sounds[v]=nil end
end
-- Play once per listener. Do not rebroadcast audio from every nearby client.
function SaspAudio(active)
    for v in pairs(sounds) do
        if not active[v] or HasSoundFinished(sounds[v]) then stop(v) end
    end
    for v in pairs(active) do
        if not sounds[v] and DoesEntityExist(v) then
            local id=GetSoundId()
            if id>=0 then
                sounds[v]=id
                PlaySoundFromEntity(id,'VEHICLES_HORNS_SIREN_1',v,0,false,0)
            end
        end
    end
end
AddEventHandler('onClientResourceStop',function(name)
    if name==GetCurrentResourceName() then SaspAudio({}) end
end)
