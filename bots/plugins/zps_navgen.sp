// EN: zps_navgen.sp
//   Batch nav mesh generation for NavBot on a dedicated server.
//   sm_nav_generate is rejected on a dedicated ZPS server (command-client check), the
//   NavBotNavMesh.Generate() native is not. With sm_navgen_auto 1 the plugin walks
//   mapcycle.txt: on each map without a nav file it generates, waits for the mesh to
//   load, then changes to the next map lacking one. Sets sm_navgen_auto 0 when done.
//   1.1.0: writes <map>.failed before generating and removes it on success - if the
//   server crashes mid-generation (zpo_frozenheart segfaults NavBot) the map is skipped.
//   1.1.2: sm_navgen_timeout, so a map that never gets a mesh does not block the queue.
// RU: плагин zps_navgen.sp
//   Пакетная генерация навмешей для NavBot на выделенном сервере.
//   sm_nav_generate на выделенном сервере ZPS отклоняется (проверка клиента команды), а
//   функция NavBotNavMesh.Generate() работает. С sm_navgen_auto 1 плагин идёт по
//   mapcycle.txt: на каждой карте без навмеша запускает генерацию, ждёт загрузки
//   навмеша и переходит на следующую карту без него. В конце ставит sm_navgen_auto 0.
//   1.1.0: перед генерацией записывает <map>.failed и удаляет его при успехе: если
//   сервер упал во время генерации (zpo_frozenheart роняет NavBot), карта пропускается.
//   1.1.2: sm_navgen_timeout, чтобы карта, для которой навмеш не появляется, не держала очередь.
#include <sourcemod>
#include <navbot>

ConVar g_cvAuto, g_cvTimeout;
bool g_bStarted;
float g_flStart;

public Plugin myinfo = { name = "ZPS NavGen", author = "play4cake", version = "1.1.2", description = "Batch NavBot nav mesh generation" };

public void OnPluginStart()
{
	g_cvAuto = CreateConVar("sm_navgen_auto", "0", "1 = generate nav meshes for every mapcycle map that lacks one.", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvTimeout = CreateConVar("sm_navgen_timeout", "1800", "Give up on a map after this many seconds without a nav mesh.", FCVAR_NONE, true, 60.0);
	RegServerCmd("sm_navgen_now", Cmd_Now, "Generate a nav mesh for the current map now.");
	CreateTimer(5.0, Timer_Tick, _, TIMER_REPEAT);
}

public void OnMapStart() { g_bStarted = false; }

public Action Cmd_Now(int args) { StartGen(); return Plugin_Handled; }

void StartGen()
{
	char map[64]; GetCurrentMap(map, sizeof(map));
	LogMessage("[NavGen] generating nav mesh for %s", map);
	char p[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, p, sizeof(p), "data/navbot/zps/%s.failed", map);
	File f = OpenFile(p, "w"); if (f != null) { f.WriteLine("generation started, not finished"); delete f; }
	g_bStarted = true; g_flStart = GetEngineTime();
	NavBotNavMesh.Generate();
}

bool NavFile(const char[] map, const char[] ext)
{
	char p[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, p, sizeof(p), "data/navbot/zps/%s.%s", map, ext);
	return FileExists(p);
}

// EN: done = mesh saved, or a previous attempt crashed the server (.failed left behind)
// RU: готово = навмеш сохранён или прошлая попытка уронила сервер (остался .failed)
bool HasNav(const char[] map) { return NavFile(map, "smnav") || NavFile(map, "failed"); }

public Action Timer_Tick(Handle t)
{
	if (!g_cvAuto.BoolValue) return Plugin_Continue;
	char map[64]; GetCurrentMap(map, sizeof(map));
	if (g_bStarted && !NavFile(map, "smnav") && GetEngineTime() - g_flStart > g_cvTimeout.FloatValue)
	{
		// EN: no mesh and no crash, for example "no walkable space": <map>.failed stays, the map is skipped
		// RU: нет ни навмеша, ни падения, например "no walkable space": <map>.failed остаётся, карта пропускается
		LogError("[NavGen] %s: no nav mesh after %.0f s, skipped", map, g_cvTimeout.FloatValue);
		g_bStarted = false;
	}
	if (g_bStarted ? !NavFile(map, "smnav") : !HasNav(map))
	{
		if (!g_bStarted) StartGen();
		return Plugin_Continue; // still generating · генерация ещё идёт
	}
	if (g_bStarted)
	{
		char p[PLATFORM_MAX_PATH];
		BuildPath(Path_SM, p, sizeof(p), "data/navbot/zps/%s.failed", map);
		DeleteFile(p);
		LogMessage("[NavGen] %s done in %.0f s", map, GetEngineTime() - g_flStart); g_bStarted = false;
	}
	// EN: current map has a mesh: move on to the next mapcycle map without one
	// RU: у текущей карты навмеш есть: переходим к следующей карте из mapcycle без навмеша
	File f = OpenFile("mapcycle.txt", "r");
	if (f == null) { LogError("[NavGen] cannot open mapcycle.txt"); return Plugin_Continue; }
	char line[64]; bool found = false;
	while (f.ReadLine(line, sizeof(line)))
	{
		TrimString(line);
		if (line[0] == 0 || line[0] == 47) continue; // skip empty and // comment lines · пропустить пустые строки и комментарии //
		if (!HasNav(line) && IsMapValid(line)) { found = true; break; }
	}
	delete f;
	if (found) { LogMessage("[NavGen] next map: %s", line); ServerCommand("changelevel %s", line); }
	else { LogMessage("[NavGen] all mapcycle maps have nav meshes"); g_cvAuto.SetInt(0); }
	return Plugin_Continue;
}
