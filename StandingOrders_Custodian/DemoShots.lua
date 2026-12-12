-- Custodian: the demo tour's screenshot mode (/soc demo shots), for the listing's screenshots. Development builds only:
-- the .toc loads this file inside a #@do-not-package@ block, release.ps1 leaves it out of the zip, and
-- tools/check-zip.js fails a zip that has it. Players never see a demo without its DEMO marker.

local KS = StandingOrdersCustodian

function KS.DemoShots()
  if not KS.demo then return KS.Print("Start the tour first (/soc demo), then /soc demo shots.") end
  KS.demo.shots = not KS.demo.shots
  KS.DemoMarkers()
  KS.Print("Screenshot mode %s: the DEMO marker is %s.", KS.demo.shots and "on" or "off", KS.demo.shots and "hidden" or "back")
end
