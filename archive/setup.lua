-- GSX-R1000R 400 ch : le .DYN est recalculé à l'installation à partir de celui du jeu,
-- selon les options (puissance, boîte, transmission finale, vitesse maxi).
local DYN = "COMMON/TUNING/BIKES/1000/GSXR1000R.DYN"

-- Courbe de couple d'origine : pic de puissance au point P11 (85,9 % de 1560 rad/s,
-- 92,83 % du couple). 117,6 N·m de couple maxi y donnent 146,3 kW = 198,9 ch.
local COUPLE_ORIGINE, CH_ORIGINE = 117.6, 198.9

local BOITES = {
  decalee = "2.052,1.714,1.500,1.360,1.269,1",      -- 2e à 6e d'origine, 6e à 1,000
  origine = "2.562,2.052,1.714,1.500,1.360,1.269",
}

-- Remplace la valeur d'une propriété ; si elle est absente (héritée de BASE1000.DYN),
-- l'ajoute à la fin des propriétés de GamePlay::GPVehicleSDK.
local function regler(dyn, nom, valeur)
  local nom_motif = (nom:gsub("%p", "%%%0"))
  local n
  dyn, n = dyn:gsub('(<prop name="' .. nom_motif .. '" value=")[^"]*(")',
    function(debut, fin) return debut .. valeur .. fin end)
  if n == 0 then
    dyn, n = dyn:gsub("(\r?\n)(\t*</props>%s*</GamePlay::GPVehicleSDK>)",
      function(eol, bloc)
        return eol .. '\t\t<prop name="' .. nom .. '" value="' .. valeur .. '" />' .. eol .. bloc
      end, 1)
  end
  if n ~= 1 then error(string.format("%s : propriété « %s » trouvée %d fois", DYN, nom, n)) end
  return dyn
end

-- 3.520 -> "3.52", 4.000 -> "4"
local function nombre(x, decimales)
  local s = string.format("%." .. decimales .. "f", x)
  if s:find("%.") then s = s:gsub("0+$", ""):gsub("%.$", "") end
  return s
end

return {
  installer = function(ttm)
    local o = ttm.options
    local couple = nombre(COUPLE_ORIGINE * o.puissance_ch / CH_ORIGINE, 1)
    local final = nombre(o.rapport_final, 3)
    local vmax = string.format("%d", o.vitesse_max_kmh)
    ttm.fichiers.modifier(DYN, function(dyn)
      dyn = regler(dyn, "Engine Peak torque", couple)
      dyn = regler(dyn, "Gearbox final ratio", final)
      dyn = regler(dyn, "Gearbox ratios", BOITES[o.boite])
      dyn = regler(dyn, "Simulation Max Speed KMH", vmax)
      return dyn
    end)
    ttm.journal("%d ch (couple %s N.m), boite %s, finale %s, %s km/h maxi",
      o.puissance_ch, couple, o.boite, final, vmax)
  end,
}
