function patch(data)
    data.scripts = jarray{
        "/player_utils/sound_controller_effect.lua"
    }
    data.defaultDuration = nil
    data.label = "Sound Controller"
    return data
end