--[[-------------------------------------------------------------------
Noxifer Network Library
Written by Derpes (Dan Robinson)
-----------------------------------------------------------------------
SHARED FILE
-------------------------------------------------------------------]]--
netSys = netSys or {}
netFuncs = netFuncs or {}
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
-------------------------------------------------------------------]]--

--Our variable type ENUMs.
local T_NIL    = 0
local T_BOOL   = 1
local T_INT    = 2
local T_FLOAT  = 3
local T_STRING = 4
local T_ENTITY = 5
local T_VECTOR = 6
local T_ANGLE  = 7
local T_COLOR  = 8
local T_TABLE  = 9

--Define our write dynamic function, which writes a value of any type with a preceding type tag.
local function WriteDyn( val )

    --Get the type of the value.
    local t = type( val )

    --If this value is nil.
    if( val == nil )then

        --Write the nil tag.
        net.WriteUInt( T_NIL, 4 )

        --Return here, as we've already written the value.
        return
        
    end

    --If this value is a boolean.
    if( t == "boolean" )then

        --Write the boolean tag and value.
        net.WriteUInt( T_BOOL, 4 )
        net.WriteBool( val )

        --Return here, as we've already written the value.
        return

    end

    --If this value is a number.
    if( t == "number" )then
       
        --If this is an integer that fits in 32 bits.
        if( math.floor( val ) == val and val >= -2147483648 and val <= 2147483647 )then

            --Write it as an int.
            net.WriteUInt( T_INT, 4 )
            net.WriteInt( val, 32 )
        
        --Otherwise, write it as a float.
        else

            --Write it as a float.
            net.WriteUInt( T_FLOAT, 4 )
            net.WriteFloat( val )

        end

        --Return here, as we've already written the value.
        return

    end

    --If this value is a string.
    if( t == "string" )then

        --Write the string tag and value.
        net.WriteUInt( T_STRING, 4 )
        net.WriteString( val )

        --Return here, as we've already written the value.
        return

    end

    --If this value is an entity.
    if( IsEntity( val ) )then

        --Write the entity tag and value.
        net.WriteUInt( T_ENTITY, 4 )
        net.WriteEntity( val )

        --Return here, as we've already written the value.
        return

    end

    --If this value is a vector.
    if( isvector( val ) )then

        --Write the vector tag and value.
        net.WriteUInt( T_VECTOR, 4 )
        net.WriteVector( val )

        --Return here, as we've already written the value.
        return

    end

    --If this value is an angle.
    if( isangle( val ) )then

        --Write the angle tag and value.
        net.WriteUInt( T_ANGLE, 4 )
        net.WriteAngle( val )

        --Return here, as we've already written the value.
        return

    end

    --If this value is a color.
    if( IsColor and IsColor( val ) )then

        --Write the color tag and value.
        net.WriteUInt( T_COLOR, 4 )
        net.WriteColor( val, true )

        --Return here, as we've already written the value.
        return

    end

    --If this is a table.
    if( t == "table" )then

        --Write the table tag and value.
        net.WriteUInt( T_TABLE, 4 )
        net.WriteString( util.TableToJSON( val ) or "{}" )

        --Return here, as we've already written the value.
        return

    end

    --Fallback, reject and print if we didn't match the data type.
    print( "[netSys] Unsupported type for WriteDyn: " .. t )

end

--Define our read dynamic function, which reads a value of any type based on a preceding type tag.
local function ReadDyn()

    --Receive our tag first.
    local tag = net.ReadUInt( 4 )

    --Handle our tag iteration to read the correct variable.
    if( tag == T_NIL )then return nil end
    if( tag == T_BOOL )then return net.ReadBool() end
    if( tag == T_INT )then return net.ReadInt( 32 ) end
    if( tag == T_FLOAT )then return net.ReadFloat() end
    if( tag == T_STRING )then return net.ReadString() end
    if( tag == T_VECTOR )then return net.ReadVector() end
    if( tag == T_ANGLE )then return net.ReadAngle() end
    if( tag == T_COLOR )then return net.ReadColor() end
    if( tag == T_ENTITY )then return net.ReadEntity() end

    --Slightly more handling for a table to convert from JSON back to a table.
    if( tag == T_TABLE )then 
        local json = net.ReadString()
        return util.JSONToTable( json, false, true )
    end

    --Fallback to return nil if we have not returned yet.
    return nil

end

--Assign our functions to our netFuncs table.
netFuncs.WriteDyn = WriteDyn
netFuncs.ReadDyn = ReadDyn