function init()
  message.setHandler("/polyheight", function(_, isLocal, args)
    if not isLocal then return end
    local enab,bool ,a, b = chat.parseArguments(args)
    local enable, inverse, top, bottom = type(enab) == "boolean" and enab or false ,type(bool) == "boolean" and bool or false , tonumber(a) or 0, tonumber(b) or 0
    if not enable then
      status.clearPersistentEffects("poly_height")
      return "Disabled polygon adjustment"
    else
      status.setStatusProperty("poly_height", {top = top, bottom = bottom, inverse = inverse})
      status.clearPersistentEffects("poly_height")
      status.setPersistentEffects("poly_height", {"poly_height"})
      return string.format("Adjusted polygon top by %s, bottom by %s", top, bottom)
    end
  end)


  message.setHandler("/sosal?", function(_, isLocal, args)
    if not isLocal then return end
    mcontroller.clearControls()

    return "Da"
  end)
end



