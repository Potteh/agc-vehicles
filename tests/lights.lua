-- Run from the resource directory with Lua 5.4.
dofile('patterns.lua')
for _,mode in ipairs(DurangoModes) do
    local lit=0
    for t=0,3599 do
        for _,side in ipairs({-1,1}) do
            local mask,f,r,p=DurangoPhase(mode,t,side)
            assert(mask>=0 and mask<=31 and p>=0 and p<=1)
            if mode=='rear' then assert(mask==0 and not f) end
            if mode=='scene' then assert(mask==31 and not f) end
            if mask~=0 or f or r then lit=lit+1 end
        end
    end
    assert((lit==0)==(mode=='off'))
end
local commands,events,threads={},{},{}
function RegisterCommand(n,f) commands[n]=f end
function RegisterNetEvent(n,f) events[n]=f end
function CreateThread(f) threads[#threads+1]=coroutine.create(f) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler() end
function AddTextEntry() end
function RegisterKeyMapping() end
function GetResourceKvpInt() return 0 end
function SetResourceKvpInt() end
function BeginTextCommandThefeedPost() end
function AddTextComponentSubstringPlayerName() end
function EndTextCommandThefeedPostTicker() end
function joaat(n) return n=='ucdur' and 456 or 123 end
local now,driver,hash,lights,draws=0,5,123,true,0
source=42
function GetGameTimer() return now end
function GetNetworkTimeAccurate() return now end
function GetPlayerPed() return 5 end
PlayerPedId=GetPlayerPed
function GetVehiclePedIsIn() return 8 end
function DoesEntityExist() return true end
function GetEntityModel() return hash end
function GetPedInVehicleSeat() return driver end
local car={state={set=function(self,key,val,sync) assert(sync) self[key]=val end}}
function Entity() return car end
function TriggerClientEvent() end
function TriggerServerEvent(n,m) events[n](m) end
function GetGamePool() return {8} end
function GetEntityCoords() return setmetatable({},{__sub=function() return {} end}) end
function GetOffsetFromEntityInWorldCoords() return {x=0,y=0,z=0} end
function IsVehicleSirenOn() return lights end
function DrawMarker() draws=draws+1 end
function DrawLightWithRange() end
local pressed,playing,disabled=false,false,false
local red,blue=0,0
function DisableControlAction(_,key) assert(key==86) disabled=true end
function IsDisabledControlJustPressed() return pressed end
function IsPauseMenuActive() return false end
function IsNuiFocused() return false end
function IsPedAPlayer() return true end
function NetworkGetPlayerIndexFromPed() return 1 end
function GetPlayerServerId() return 42 end
function GetSoundId() return 9 end
function PlaySoundFromEntity(id,tone,v) assert(id==9 and v==8 and tone=='VEHICLES_HORNS_SIREN_1') playing=true end
function HasSoundFinished() return false end
function StopSound() playing=false end
function ReleaseSoundId() end
function DrawMarker(...)
    draws=draws+1
    local r,_,b=select(14,...)
    if r>b then red=red+1 else blue=blue+1 end
end
dofile('registry.lua')
DurangoAudio=nil
DurangoControl=nil
dofile('client.lua')
local set=events['agc_durango:setPattern']
set('invalid');assert(car.state[DurangoKey]==nil)
driver=6;set('rear');assert(car.state[DurangoKey]==nil)
now=400;driver=5;hash=1;set('rear');assert(car.state[DurangoKey]==nil)
now=800;hash=123;commands.durpattern(nil,{});assert(car.state[DurangoKey]=='pursuit')
set('off');assert(car.state[DurangoKey]=='pursuit')
local function frame()
    draws=0
    for _,co in ipairs(threads) do assert(coroutine.resume(co)) end
    return draws
end
assert(frame()>0)
lights=false;assert(frame()==0)
lights=true;now=1200;set('rear');assert(frame()==1)
commands.durvisuals();assert(frame()==0)
commands.durvisuals();now=1600;set('off');assert(frame()==0)
print('Pattern, permission, rate limit, siren and visibility tests passed')
lights=false
now=1920;pressed=true;red=0;blue=0
assert(frame()>0 and disabled and playing and blue>0 and red==0)
pressed=false;now=2240;assert(frame()>0 and red>0 and playing)
commands.durvisuals(nil,{'off'});assert(frame()==0 and playing)
commands.durvisuals(nil,{'on'});assert(frame()>0)
now=2560;pressed=true;assert(frame()==0 and not playing)
pressed=false;now=2880;commands.durlights(nil,{'on'});assert(frame()>0 and not playing)
now=3200;commands.dursiren();assert(frame()>0 and playing)
driver=0;disabled=false;now=3520;assert(frame()==0 and not playing and not disabled)
driver=6;pressed=true;now=3840;assert(frame()==0 and not playing and not disabled)
driver=5;hash=1;now=4160;assert(frame()==0 and not disabled)
print('Driver horn interception, both colors, manual siren, silent lights and exit cleanup passed')

driver=5;hash=123;now=4480;pressed=true
local play=PlaySoundFromEntity
function PlaySoundFromEntity() error('simulated audio failure') end
assert(frame()>0 and not playing)
pressed=false;now=4800;PlaySoundFromEntity=play
assert(frame()>0 and playing)
assert(DurangoAudio==nil and DurangoControl==nil)
print('Integrated audio, fault isolation and recovery passed')
