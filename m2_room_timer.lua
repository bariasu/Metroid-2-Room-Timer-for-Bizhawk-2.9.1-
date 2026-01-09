local ROOM_ADDRESS = 0xD058 --memory location of current room value
local VRAM_ADDRESS = 0xD065 --VRAM tiles update source bank
local CURRENT_ROOM --stores the room value itself
local CURRENT_VRAM --stores VRAM related value
local CHECK_ROOM = memory.read_u8(ROOM_ADDRESS) --checks against current room value to detect area transition
local CHECK_VRAM = memory.read_u8(VRAM_ADDRESS) --checks current vram against previously stored value to detect screen transitions where the room value does not change

local MINUTES = 0
local SECONDS = 0
local FRAMES = 0

local DELAY_TIMER = 0

gui.use_surface("emucore")
gui.defaultPixelFont("gens") --change "gens" to "fceux" for different font (coordinates in gui.pixelText functions will need to be adjusted, as well as the drawRectangle function)

--main loop that runs the timer
while true do
    gui.drawRectangle(123, 7, 33, 0, "black", "black") --adds line of pixels under timer to extend the box around the timer slightly lower

    if DELAY_TIMER > 0 then --a transition was triggered, pauses the timer for 40 frames so the player can see what the room time was
        DELAY_TIMER = DELAY_TIMER - 1
        if FRAMES >= 10 then
            gui.pixelText(146, 0, [["]] .. FRAMES, "white", "black")
        else
            gui.pixelText(146, 0, [["]] .. "0" .. FRAMES, "white", "black")
        end
        if SECONDS >= 10 then
            gui.pixelText(137, 0, SECONDS, "white", "black")
        else
            gui.pixelText(137, 0, "0" .. SECONDS, "white", "black")
        end
        if MINUTES >= 10 then
            gui.pixelText(123, 0, MINUTES .. "'", "white", "black")
        else
            gui.pixelText(123, 0, "0" .. MINUTES .. "'", "white", "black")
        end

        if DELAY_TIMER == 0 then --a transition was triggered and the room time was displayed during the transition, reset the timer
            MINUTES = 0
            SECONDS = 0
            FRAMES = 0
        end

    else
        CURRENT_ROOM = memory.read_u8(ROOM_ADDRESS) --store current values
        CURRENT_VRAM = memory.read_u8(VRAM_ADDRESS)

        if CURRENT_ROOM ~= 0 then --only allows timer to run if the current room is not the title screen
            if CURRENT_ROOM == CHECK_ROOM or not CURRENT_VRAM == CHECK_VRAM then --detecting transitions
                --below this is the timer
                if FRAMES >= 10 then --these >= statements checks for single digit numbers and adds the '0' in front of them
                    gui.pixelText(146, 0, [["]] .. FRAMES, "white", "black")
                    if FRAMES == 59 then
                        FRAMES = 0
                    else
                        FRAMES = FRAMES + 1
                    end
                else
                    gui.pixelText(146, 0, [["]] .. "0" .. FRAMES, "white", "black")
                    FRAMES = FRAMES + 1
                end

                if MINUTES >= 10 then
                    gui.pixelText(123, 0, MINUTES .. "'", "white", "black")
                else
                    gui.pixelText(123, 0, "0" .. MINUTES .. "'", "white", "black")
                end

                if SECONDS >= 10 then
                    gui.pixelText(137, 0, SECONDS, "white", "black")
                    if SECONDS == 59 and FRAMES == 0 then
                        SECONDS = 0
                        MINUTES = MINUTES + 1
                    end
                else
                    gui.pixelText(137, 0, "0" .. SECONDS, "white", "black")
                end
                if FRAMES == 0 then
                    SECONDS = SECONDS + 1
                end

            else --a transition was triggered, update the values from ram and set the counter to display the previous room time for 40 frames
                CHECK_ROOM = memory.read_u8(ROOM_ADDRESS)
                CHECK_VRAM = memory.read_u8(VRAM_ADDRESS)
                DELAY_TIMER = 40
            end
        end
    end
    if CURRENT_ROOM == 0 then
        MINUTES = 0
        SECONDS = 0
        FRAMES = 0
    end
    emu.frameadvance()
end
