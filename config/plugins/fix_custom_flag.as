// EN: fix_custom_flag.as
//   Works around a bug in ZPS 3.3.1 (build 3188): the game never initialises its
//   "auto balance blocked" flag when a map loads, so it holds random memory. Auto balance may
//   stay blocked until the first round starts, and the server may get the "Custom" label.
//   This plugin sets the flag to false when the plugin, a map or a round starts.
// RU: плагин fix_custom_flag.as
//   Обходит ошибку в ZPS 3.3.1 (сборка 3188): при загрузке карты игра не задаёт начальное значение
//   флага "auto balance blocked", и в нём случайное содержимое памяти. Автобаланс может
//   остаться заблокированным до начала первого раунда, а сервер может получить метку "Custom".
//   Плагин ставит флаг в false при запуске плагина, карты или раунда.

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
