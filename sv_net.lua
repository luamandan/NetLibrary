--[[-------------------------------------------------------------------
Noxifer Network Library
Written by Derpes (Dan Robinson)
-----------------------------------------------------------------------
SERVERSIDE FILE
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

Serverside Example:
netSys[ ply:SteamID64() ][ "PlayerName" ] = "Dan"
-------------------------------------------------------------------]]--

--Define our netmessages.
util.AddNetworkString( "netSys_Update" )
util.AddNetworkString( "netSys_UpdateKey" )
util.AddNetworkString( "netSys_RemovePlayer")

--Define how many keys (players) we will send per chunk on an initial spawn.
--If we start to experience issues with sending too much data at once, we can lower this value to send in smaller chunks.
local iKeysPerChunk = 32

--Metafunction for getting a player netvar.
function PLAYER:GetNetVar( key )

    --If the player does not have this value, return nil.
    if( !netSys[ self:SteamID64() ] || !netSys[ self:SteamID64() ][ key ] )then return nil end

    --Return the value for this key.
    return netSys[ self:SteamID64() ][ key ]

end

--Metafunction for setting a player netvar.
function PLAYER:SetNetVar( key, value, personal )

    --If this is a personal netvar (no other players should receive this netvar).
    if( personal )then

        --Send the netvar to the player only.
        net.Start( "netSys_UpdateKey" )
            net.WriteString( self:SteamID64() )
            net.WriteString( key )
            netFuncs.WriteDyn( value )
        net.Send( self )

        --Return here so we don't set this netvar for other players.
        return

    end

    --If a key for this player does not exist in our netvar table.
    if( !netSys[ self:SteamID64() ] )then

        --Create the players key in the table, with our key and value set.
        netSys[ self:SteamID64() ] = {
            [ key ] = value
        }

    --If the player already has a key in the netvar table.
    else

        --Set the key and value for the player.
        netSys[ self:SteamID64() ][ key ] = value

    end

    --Send the netvar to all players.
    net.Start( "netSys_UpdateKey" )
        net.WriteString( self:SteamID64() )
        net.WriteString( key )
        netFuncs.WriteDyn( value )
    net.Broadcast()

end

--Our PlayerInitialSpawn hook to send netvars to players when they join.
hook.Add( "PlayerInitialSpawn", "netSys_PlayerInitialSpawn", function( ply )

    --Define a table to hold our current chunk of netvars.
    local tChunk = {}

    --Define a counter to count how many netvars we've added to our current chunk.
    local iChunkCount = 0

    --Loop through our netvars.
    for sID, tData in pairs( netSys ) do

        --Add this netvar to our chunk.
        tChunk[ sID ] = tData

        --Increase our chunk counter.
        iChunkCount = iChunkCount + 1

        --If we've added enough netvars to our chunk.
        if( iChunkCount >= iKeysPerChunk )then

            --Send the chunk to the player.
            net.Start( "netSys_Update" )
                net.WriteTable( tChunk )
            net.Send( ply )

            --Reset our chunk and chunk counter for the next send.
            tChunk = {}
            iChunkCount = 0

        end

    end

    --If we have any leftover netvars
    if( iChunkCount > 0 )then

        --Send the chunk to the player.
        net.Start( "netSys_Update" )
            net.WriteTable( tChunk )
        net.Send( ply )

    end

end )

--Our PlayerDisconnected hook to remove players from the receivers table when they leave.
hook.Add( "PlayerDisconnected", "netSys_PlayerDisconnected", function( ply )

    --If the player does not have a key in our netvar table, return here.
    if( !netSys[ ply:SteamID64() ] )then return end

    --Remove the player from our netvar table.
    netSys[ ply:SteamID64() ] = nil

    --Broadcast the key removal to all players.
    net.Start( "netSys_RemovePlayer" )
        net.WriteString( ply:SteamID64() )
    net.Broadcast()

end )