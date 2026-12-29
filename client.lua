
local sounds={}
local function driverCar()
    local ped=PlayerPedId()
    local v=GetVehiclePedIsIn(ped,false)
    if v~=0 and IsDurango(v) and GetPedInVehicleSeat(v,-1)==ped then return v end
end
local function DurangoControl(v)
    local data=Entity(v).state[DurangoSwitch]
    if type(data)~='table' or not DurangoSwitchValid(data.value) then return 'auto' end
    local ped=GetPedInVehicleSeat(v,-1)
    if ped==0 or not IsPedAPlayer(ped) then return 'auto' end
    local player=NetworkGetPlayerIndexFromPed(ped)
    if player<0 or GetPlayerServerId(player)~=data.driver then return 'auto' end
    return data.value
end
local function switch(value)
    local v=driverCar()
    if not v then return end
    if not value then value=DurangoControl(v)=='on' and 'off' or 'on' end
    TriggerServerEvent('agc_durango:switch',value)
end
RegisterCommand('dursiren',function() switch() end,false)
RegisterCommand('durlights',function(_,args)
    local v=driverCar()
    if not v then return end
    local mode=(args[1] or 'on'):lower()
    if mode=='on' then switch('silent')
    elseif mode=='auto' or mode=='off' then switch(mode)
    else print('[Durango] /durlights on | off | auto') end
end,false)
RegisterCommand('durhorn',function()
    local v=driverCar()
    if v then StartVehicleHorn(v,400,joaat('HELDDOWN'),false) end
end,false)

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
local function DurangoAudio(active)
    for v in pairs(sounds) do
        if not active[v] or HasSoundFinished(sounds[v]) then stop(v) end
    end
    for v in pairs(active) do
        if not sounds[v] and DoesEntityExist(v) then
            local id=GetSoundId()
            if id>=0 then
                local ok,err=pcall(PlaySoundFromEntity,id,'VEHICLES_HORNS_SIREN_1',v,0,false,0)
                if not ok then
                    ReleaseSoundId(id)
                    error(err)
                end
                sounds[v]=id
            end
        end
    end
end
AddEventHandler('onClientResourceStop',function(name)
    if name==GetCurrentResourceName() then DurangoAudio({}) end
end)

local audioFailed=false
local function updateAudio(active)
    local ok,err=pcall(DurangoAudio,active)
    if not ok and not audioFailed then
        print('[Durango 1.0.0] Siren error, lights still active: '..tostring(err))
    end
    audioFailed=not ok
end

AddTextEntry('SASPDUR','Durango SRT State Police')
AddTextEntry('UCDUR','Durango SRT Unmarked')
AddTextEntry('DODGE','Dodge')
local function report(msg)
    print('[Durango] '..msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end
RegisterCommand('durcheck',function(_,args)
    local model=joaat(args[1]=='ucdur' and 'ucdur' or 'saspdur')
    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        report('Durango not registered. Check resource startup and vehicles.meta.')
        return
    end
    print('[Durango 1.0.0] Requesting model without spawning')
    RequestModel(model)
    local start = GetGameTimer()
    while not HasModelLoaded(model) and GetGameTimer()-start < 10000 do Wait(50) end
    if HasModelLoaded(model) then
        report(('Durango loaded. Seats reported by game: %d'):format(GetVehicleModelNumberOfSeats(model)))
    else
        report('Durango streaming timed out. Check F8 for errors.')
    end
    SetModelAsNoLongerNeeded(model)
end,false)

local function modeOf(v)
    local mode=Entity(v).state[DurangoKey]
    return DurangoValid(mode) and mode or 'response'
end
RegisterNetEvent('agc_durango:confirmed',function(mode)
    if DurangoValid(mode) then report('SASP pattern: '..mode..' | E = siren | /durlights on = silent') end
end)
RegisterCommand('durpattern',function(_,args)
    local ped=PlayerPedId()
    local v=GetVehiclePedIsIn(ped,false)
    if v==0 or not IsDurango(v) or GetPedInVehicleSeat(v,-1)~=ped then
        return report('Use the driver seat of either police Durango.')
    end
    local mode=args[1] and args[1]:lower()
    if not mode then
        local current=modeOf(v)
        for i,name in ipairs(DurangoModes) do
            if current==name then mode=DurangoModes[i%#DurangoModes+1] break end
        end
    end
    if not DurangoValid(mode) then return report(table.concat(DurangoModes,' / ')) end
    TriggerServerEvent('agc_durango:setPattern',mode)
end,false)

local hidden=GetResourceKvpInt('hideDurangoEffects')==1
RegisterNetEvent('agc_durango:switched',function(value)
    report('SASP: '..value..(hidden and ' | /durvisuals on to show lights' or ''))
end)
RegisterCommand('durvisuals',function(_,args)
    local arg=args and args[1]
    if arg=='on' then hidden=false elseif arg=='off' then hidden=true else hidden=not hidden end
    SetResourceKvpInt('hideDurangoEffects',hidden and 1 or 0)
    report(hidden and 'Extra SASP lighting hidden locally' or 'Extra SASP lighting visible locally')
end,false)

RegisterCommand('durstatus',function()
    local v=GetVehiclePedIsIn(PlayerPedId(),false)
    if v==0 or not IsDurango(v) then return report('Enter Durango first.') end
    report(('1.0.0 | %s | %s | hidden=%s | native=%s'):format(DurangoControl(v),modeOf(v),tostring(hidden),tostring(IsVehicleSirenOn(v))))
end,false)
local nearby={}
CreateThread(function()
    while true do
        local nextList,audio={},{}
        local pos=GetEntityCoords(PlayerPedId())
        for _,v in ipairs(GetGamePool('CVehicle')) do
            if DoesEntityExist(v) and IsDurango(v) then
                local distance=#(pos-GetEntityCoords(v))
                if distance<160 then
                    local control=DurangoControl(v)
                    if control=='on' then audio[v]=true end
                    if not hidden and distance<110 and control~='off' then
                        nextList[#nextList+1]={v=v,mode=modeOf(v),manual=control~='auto',close=distance<48}
                    end
                end
            end
        end
        nearby=nextList
        updateAudio(audio)
        Wait(200)
    end
end)

local function flash(v,side,mode,ms,close)
    local mask,front,rear,power=DurangoPhase(mode,ms,side)
    if mask==0 and not front and not rear then return end
    local r,g,b=255,14,6
    if side<0 then r,g,b=8,64,255 end
    local function lamp(x,y,z,size,range)
        local p=GetOffsetFromEntityInWorldCoords(v,x*side,y,z)
        DrawMarker(28,p.x,p.y,p.z,0.,0.,0.,0.,0.,0.,size,.049,.042,r,g,b,
            math.floor(242*power),false,false,2,false,nil,nil,false)
        if close and range then
            DrawLightWithRange(p.x,p.y,p.z,r,g,b,range,4.0*power)
        end
    end
    if mask~=0 then
        if close then
            for i=0,4 do
                if (mask & (1<<i))~=0 then
                    local x=.12+.11*i
                    lamp(x,.676-.31*x*x,1.32,.063,i==(mask==10 and 1 or 2) and 5.5 or nil)
                end
            end
        else lamp(.35,.64,1.32,.15) end
    end
    if front then lamp(.31,2.315,.69,.052,3.0) end
    if rear then lamp(.43,-2.525,1.21,.126,3.8) end
end
CreateThread(function()
    while true do
        local active=false
        if not hidden and #nearby>0 then
            local ms=GetNetworkTimeAccurate()
            for _,item in ipairs(nearby) do
                local v=item.v
                if item.mode~='off' and DoesEntityExist(v) and IsDurango(v) and (item.manual or IsVehicleSirenOn(v)) then
                    active=true
                    flash(v,-1,item.mode,ms,item.close)
                    flash(v,1,item.mode,ms,item.close)
                end
            end
        end
        Wait(active and 0 or 100)
    end
end)

-- Optional key bindings cannot block the lighting or audio threads.
for command,label in pairs({durhorn='Horn',durpattern='Cycle supplemental lights'}) do
    local ok,err=pcall(RegisterKeyMapping,command,'Durango | '..label,'keyboard','')
    if not ok then print('[Durango] Key binding unavailable: '..tostring(err)) end
end
print('[Durango 1.0.0] Integrated siren and lights ready')
