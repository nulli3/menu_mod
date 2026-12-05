// Scripts of MenuMod: what its Lua code can't do through Cyber Engine Tweaks alone.
//
// They are compiled by redscript (https://github.com/jac3km4/redscript) when the game starts, so redscript has to be
// installed, and this file has to be in 'r6\scripts\menu_mod' folder of the game (deploy.ps1 puts it there).
// The features which need the scripts say so in the menu when the scripts are not there. The rest of the mod works
// without them.

// Version of this file. The Lua code asks for it to find out if the scripts are there and are not older than it needs.
public func MenuModScriptsVersion() -> Int32 {
  return 1;
}

// Turns the camera of the player to a place of the world: see AimRequest for what can be asked for.
//
// The game has a function for it, TargetingSystem.LookAt, which takes the request as an 'out' parameter.
// Cyber Engine Tweaks does not pass such parameters from Lua (the function gets an empty request instead),
// so the request is passed on from here.
public func MenuModLookAt(player: ref<GameObject>, request: AimRequest) {
  let localRequest: AimRequest = request;
  if !IsDefined(player) {
    return;
  }
  GameInstance.GetTargetingSystem(player.GetGame()).LookAt(player, localRequest);
}
