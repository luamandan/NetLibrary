--[[-------------------------------------------------------------------
Noxifer Network Library
Written by Derpes (Dan Robinson)
-----------------------------------------------------------------------
CLIENTSIDE FILE
-------------------------------------------------------------------]]--
netSys = netSys or {}
--[[-------------------------------------------------------------------
Data types received via type():
    nil
    string
    number - Includes floats
    boolean
    Entity
    Angle
    Vector
    table - Includes Color()

Clientside Example:
netSys[ ply:SteamID64() ][ key ] = value
-------------------------------------------------------------------]]--

--Our metafunction for getting a player netvar.
function PLAYER:GetNetVar( key )

    --If the player does not have this value, return nil.
    if( !netSys[ self:SteamID64() ] || !netSys[ self:SteamID64() ][ key ] )then return nil end

    --Return the value for this key.
    return netSys[ self:SteamID64() ][ key ]

end

--Our metafunction for setting a value against the player clientside.
function PLAYER:SetNetVar( key, value )

    --If the player does not have this value.
    if( !netSys[ self:SteamID64() ] )then
        
        --Create the player's key in the table, with our key and value set.
        netSys[ self:SteamID64() ] = {
            [ key ] = value,
        }
        
    else

        --Set the key and value for the player.
        netSys[ self:SteamID64() ][ key ] = value

    end

end

--Receive our netmessage.
net.Receive( "netSys_Update", function()

    --Read the player entity.
    local tReceived = net.ReadTable() or {}

    --If the table is empty, return here.
    if( table.Count( tReceived ) == 0 )then return end

    --Loop through our received table and populate our netSys variable with the received data.
    for sID, tData in pairs( tReceived )do

        --If this player does not exist as a key.
        if( !netSys[ sID ] )then

            --Create a key for this player.
            netSys[ sID ] = tData

        end

        --Populate accordingly.
        netSys[ sID ] = tData

    end

end )

--Receive our update key netmessage.
net.Receive( "netSys_UpdateKey", function()

    --Read our received values.
    local sID = net.ReadString()
    local sKey = net.ReadString()
    local value = netFuncs.ReadDyn()

    --If the entity does not exist as a key.
    if( !netSys[ sID ] )then

        --Create a key for this entity.
        netSys[ sID ] = {
            [ sKey ] = value
        }

    end

    --Populate accordingly.
    netSys[ sID ][ sKey ] = value

end )

--Receive our remove player netmessage.
net.Receive( "netSys_RemovePlayer", function()

    --Read our received values.
    local sID = net.ReadString()

    --Remove the player from our netSys variable if they exist.
    if( netSys[ sID ] )then
        netSys[ sID ] = nil
    end

end )