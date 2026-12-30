// EN: zps_autobots.sp
//   Keeps a fixed number of NavBot bots on every map. NavBot's own quota plugin refuses to
//   add bots on a map without a nav mesh, so this one adds them with sm_navbot_add and tops
//   them up if some get kicked. It always keeps sm_autobots_free_slots slots free for people:
//   when a player connects, extra bots are kicked right away.
//   1.1.1: one timer. At server start the timer is created only in OnMapStart (OnPluginStart
//   does it only on a late load), and bots are added at most once in 2 seconds.
// RU: плагин zps_autobots.sp
//   Держит заданное число ботов NavBot на каждой карте. Плагин квоты самого NavBot отказывается
//   добавлять ботов на карте без навмеша, поэтому этот добавляет их через sm_navbot_add и
//   доводит до нужного числа, если кого-то выкинуло. Для людей всегда свободны sm_autobots_free_slots мест:
//   когда подключается игрок, лишние боты отключаются сразу.
//   1.1.1: один таймер. При запуске сервера таймер создаётся только в OnMapStart (OnPluginStart
//   создаёт его только при поздней загрузке), а боты добавляются не чаще раза в 2 секунды.
#include <sourcemod>

ConVar g_cvCount, g_cvDelay, g_cvFree;
Handle g_hTimer = null;
bool g_bLate = false;
float g_fLastAdd = -100.0;

public Plugin myinfo = { name = "ZPS Auto Bots", author = "play4cake", version = "1.1.1", description = "Keeps N NavBot bots on every map" };

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	g_bLate = late;
	return APLRes_Success;
}

public void OnPluginStart()
{
	g_cvCount = CreateConVar("sm_autobots_count", "10", "How many NavBot bots to keep in game (0 = off).", FCVAR_NONE, true, 0.0, true, 30.0);
	g_cvDelay = CreateConVar("sm_autobots_delay", "10.0", "Seconds after map start before adding bots.", FCVAR_NONE, true, 1.0);
	g_cvFree  = CreateConVar("sm_autobots_free_slots", "2", "Slots always kept free for real players (bots are kicked to make room).", FCVAR_NONE, true, 0.0);
	AutoExecConfig(true, "zps_autobots");
	// EN: late load only (sm plugins load/reload); at server start OnMapStart does it
	// RU: только при поздней загрузке (sm plugins load/reload); при запуске сервера это делает OnMapStart
	if (g_bLate) StartTimer();
}

public void OnMapStart() { StartTimer(); }

// EN: SourceMod kills TIMER_FLAG_NO_MAPCHANGE timers on a map change, so just forget the handle
// RU: При смене карты SourceMod сам удаляет таймеры TIMER_FLAG_NO_MAPCHANGE, поэтому просто забываем дескриптор
public void OnMapEnd() { g_hTimer = null; }

// EN: A real player is joining: free a slot right away instead of waiting for the timer.
// RU: Заходит настоящий игрок: освобождаем место сразу, не дожидаясь таймера.
public void OnClientConnected(int client)
{
	if (!IsFakeClient(client) && g_hTimer != null) RequestFrame(Frame_Check);
}

void Frame_Check(any data) { Timer_Check(null); }

void StartTimer()
{
	if (g_hTimer != null) return;
	g_hTimer = CreateTimer(g_cvDelay.FloatValue, Timer_First, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_First(Handle t)
{
	g_hTimer = CreateTimer(15.0, Timer_Check, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
	Timer_Check(null);
	return Plugin_Stop;
}

public Action Timer_Check(Handle t)
{
	int bots = 0, humans = 0;
	int botList[MAXPLAYERS + 1];
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsClientConnected(i) || IsClientSourceTV(i)) continue;
		if (IsFakeClient(i)) botList[bots++] = i; else humans++;
	}
	int want = g_cvCount.IntValue;
	int room = MaxClients - humans - g_cvFree.IntValue;
	if (want > room) want = room;
	if (want < 0) want = 0;
	if (bots > want)
		for (int n = bots - 1; n >= want; n--) KickClient(botList[n], "Making room for players");
	else if (bots < want && GetEngineTime() - g_fLastAdd >= 2.0)
	{
		// EN: sm_navbot_add runs at the end of the frame: a second check in the same frame would add the bots twice
		// RU: sm_navbot_add выполняется в конце кадра: вторая проверка в том же кадре добавила бы ботов дважды
		g_fLastAdd = GetEngineTime();
		for (int n = bots; n < want; n++) ServerCommand("sm_navbot_add");
	}
	return Plugin_Continue;
}
