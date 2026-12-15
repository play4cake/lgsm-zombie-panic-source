// fix_custom_flag.as
// Works around a bug in ZPS 3.3.1 (build 3188): the game never initialises its
// "auto balance blocked" flag when a map loads, so it holds random memory. Auto balance may
// stay blocked until the first round starts, and the server may get the "Custom" label.
// This plugin sets the flag to false when the plugin, a map or a round starts.

void ResetAutoBalanceBlocked()
{
	Globals.SetAutoBalanceBlocked( false );
}

void OnPluginInit()
{
	PluginData::SetName( "Custom Flag Fix" );
	PluginData::SetAuthor( "play4cake" );
	ResetAutoBalanceBlocked();
}

void OnMapInit()
{
	ResetAutoBalanceBlocked();
}

void OnNewRound()
{
	ResetAutoBalanceBlocked();
}
