local Core = exports['vanta-core']:GetCoreObject({ 'Functions' })

-- Houses the calling player's character owns. It used to take the citizen id from the client, so any
-- client could look up anyone's houses. Only runs when a housing resource is installed.
Core.Functions.CreateCallback('vanta-spawn:server:getOwnedHouses', function(source, cb)
    local Player = Core.Functions.GetPlayer(source)
    if not Player or (GetResourceState('vanta-houses') == 'missing' and GetResourceState('qb-houses') == 'missing') then return cb({}) end
    cb(MySQL.query.await('SELECT house FROM player_houses WHERE citizenid = ?', { Player.PlayerData.citizenid }) or {})
end)
