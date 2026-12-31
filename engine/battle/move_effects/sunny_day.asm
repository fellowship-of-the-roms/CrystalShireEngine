BattleCommand_StartSun:
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jmp z, BattleEffect_ButItFailed

	ld a, WEATHER_SUN
	ld [wBattleWeather], a
	ld a, 5
	ld [wWeatherCount], a
	ld hl, SunGotBrightText
	jmp AnimateCurrentMoveText
