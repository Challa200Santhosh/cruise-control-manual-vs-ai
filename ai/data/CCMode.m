classdef CCMode < Simulink.IntEnumType
    %CCMODE Cruise-control operating modes (SPEC §2.1).
    enumeration
        OFF(0)
        STANDBY(1)
        ENGAGED(2)
        OVERRIDE(3)
    end
    methods (Static)
        function retVal = getDefaultValue()
            retVal = CCMode.OFF;
        end
    end
end
