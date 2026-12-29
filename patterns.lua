DurangoModes = {'response','pursuit','scene','rear','off'}
DurangoKey = 'agcDurangoMode'
function DurangoValid(mode)
    for _,name in ipairs(DurangoModes) do if name==mode then return true end end
    return false
end

-- Returns windshield module bit mask (inside to outside), grille, rear and brightness.
function DurangoPhase(mode,ms,side)
    if mode=='off' then return 0,false,false,0 end
    local function turn(period)
        return (ms+(side==1 and period//2 or 0))%period
    end
    if mode=="response" then
        local on=turn(640)<320 and ms%160<105
        return on and 31 or 0,on,on,1
    end
    if mode=='rear' then
        local p=turn(1200)
        return 0,false,p<170 or (p>=285 and p<455),0.72
    elseif mode=='scene' then
        return 31,false,turn(1800)<800,0.26
    elseif mode=='pursuit' then
        local p=turn(720)
        local mask=p<320 and (p//80%2==0 and 21 or 10) or 0
        return mask,turn(720)>=360 and turn(720)<620,p<260,1
    end
    local p=turn(1200)
    local on=p<160 or (p>=260 and p<420)
    return on and 31 or 0,on,p>=600 and p<990,0.85
end

DurangoSwitch='agcDurangoSwitch'
function DurangoSwitchValid(value)
    return value=='on' or value=='silent' or value=='off' or value=='auto'
end

function IsDurango(v)
    local h=GetEntityModel(v)
    return h==joaat('saspdur') or h==joaat('ucdur')
end
