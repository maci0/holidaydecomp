# Host a new island and let the guest in. Both windows are 800x600, with the same view of the same island.
start host /en /size=800x600
window host "Holiday Island Plus" 500x334
drag host 392 228 340 228           # no rivals, so only the players change the world
click host 408 316                  # 2 players
window host "Holiday Island LAN - Host" 430x120
start guest /en /size=800x600
asked
click host 245 92                   # Allow Guest
connected
window host "Holiday Island Plus" 800x600
window guest "Holiday Island LAN - Guest" 800x600
expect company == 1
expect companies == 2
expect turn > 0
