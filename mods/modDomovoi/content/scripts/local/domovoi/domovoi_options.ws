// Domovoi: game options shown in Domovoi's menu, and the recommended Smart AutoLoot settings.
// Domovoi keeps no copy of the game options: each Domovoi switch is set to the game's value when
// the options menu opens, and a change is handed to the game's own options handler, so the
// game does exactly what its Accessibility menu would do.

// Domovoi switch -> game option (group Accessibility).
function Domovoi_MirroredOption( domovoiOption : name ) : name
{
	switch ( domovoiOption )
	{
		case 'DomovoiGameOils':
			return 'AutoApplyBladeOils';
		case 'DomovoiGameWeightless':
			return 'WeightlessItems';
		case 'DomovoiGameNoDurability':
			return 'DisableDurabilityItem';
		case 'DomovoiGameAutoHeal':
			return 'LowHPAutoHealOn';
	}
	return '';
}

function Domovoi_MirrorFor( gameOption : name ) : name
{
	switch ( gameOption )
	{
		case 'AutoApplyBladeOils':
			return 'DomovoiGameOils';
		case 'WeightlessItems':
			return 'DomovoiGameWeightless';
		case 'DisableDurabilityItem':
			return 'DomovoiGameNoDurability';
		case 'LowHPAutoHealOn':
			return 'DomovoiGameAutoHeal';
	}
	return '';
}

function Domovoi_SyncMirrorsFromGame()
{
	var config : CInGameConfigWrapper;
	var options : array< name >;
	var value : string;
	var i : int;

	config = theGame.GetInGameConfigWrapper();
	options.PushBack( 'AutoApplyBladeOils' );
	options.PushBack( 'WeightlessItems' );
	options.PushBack( 'DisableDurabilityItem' );
	options.PushBack( 'LowHPAutoHealOn' );
	for ( i = 0; i < options.Size(); i += 1 )
	{
		value = config.GetVarValue( 'Accessibility', options[i] );
		if ( value != "true" )
		{
			value = "false";
		}
		config.SetVarValue( 'Domovoi', Domovoi_MirrorFor( options[i] ), value );
	}
}

// Fills in Domovoi's own switches the first time, so the menu shows the real defaults.
function Domovoi_WriteDefaults()
{
	var config : CInGameConfigWrapper;
	var switches : array< name >;
	var i : int;

	config = theGame.GetInGameConfigWrapper();
	switches.PushBack( 'DomovoiOnMeditation' );
	switches.PushBack( 'DomovoiInventoryButton' );
	switches.PushBack( 'DomovoiEquip' );
	switches.PushBack( 'DomovoiHorse' );
	switches.PushBack( 'DomovoiRunes' );
	switches.PushBack( 'DomovoiAlchemy' );
	switches.PushBack( 'DomovoiSell' );
	switches.PushBack( 'DomovoiNotify' );
	switches.PushBack( 'DomovoiAutoLoot' );
	switches.PushBack( 'DomovoiCharacter' );
	switches.PushBack( 'DomovoiMutations' );
	switches.PushBack( 'DomovoiAutosave' );
	for ( i = 0; i < switches.Size(); i += 1 )
	{
		if ( config.GetVarValue( 'Domovoi', switches[i] ) == "" )
		{
			config.SetVarValue( 'Domovoi', switches[i], "true" );
		}
	}
	if ( config.GetVarValue( 'Domovoi', 'DomovoiValueGuard' ) == "" )
	{
		config.SetVarValue( 'Domovoi', 'DomovoiValueGuard', "0" );
	}
	if ( config.GetVarValue( 'Domovoi', 'DomovoiBuild' ) == "" )
	{
		config.SetVarValue( 'Domovoi', 'DomovoiBuild', "0" );
	}
}

// ---------------------------------------------------------------------------------------------
// Smart AutoLoot (optional companion mod, never required)
// ---------------------------------------------------------------------------------------------

function Domovoi_IsSmartAutoLootInstalled() : bool
{
	var config : CInGameConfigWrapper;
	var i, count : int;

	config = theGame.GetInGameConfigWrapper();
	count = config.GetGroupsNum();
	for ( i = 0; i < count; i += 1 )
	{
		if ( config.GetGroupName( i ) == 'AutoLoot' )
		{
			return true;
		}
	}
	return false;
}

function Domovoi_SetIfDifferent( config : CInGameConfigWrapper, group : name, option : name, value : string ) : bool
{
	if ( config.GetVarValue( group, option ) == value )
	{
		return false;
	}
	config.SetVarValue( group, option, value );
	return true;
}

// Enabled, never steal, leave quest items for the loot window, nothing during combat, 5 m radius.
function Domovoi_ApplyAutoLootRecommendations()
{
	var config : CInGameConfigWrapper;
	var changed : bool;

	if ( !Domovoi_IsOn( 'DomovoiAutoLoot' ) || !Domovoi_IsSmartAutoLootInstalled() )
	{
		return;
	}
	config = theGame.GetInGameConfigWrapper();
	changed = Domovoi_SetIfDifferent( config, 'AutoLoot', 'AutoLootEnabled', "true" ) || changed;
	changed = Domovoi_SetIfDifferent( config, 'AutoLoot', 'TheftMode', "1" ) || changed;
	changed = Domovoi_SetIfDifferent( config, 'AutoLoot', 'LootQuest', "false" ) || changed;
	changed = Domovoi_SetIfDifferent( config, 'AutoLoot', 'DisableInCombat', "true" ) || changed;
	// A small radius: only what lies right next to Geralt. Independent category radii would
	// override the master radius, so they stay off.
	changed = Domovoi_SetIfDifferent( config, 'AutoLoot', 'CustomRadiiEnabled', "false" ) || changed;
	if ( StringToFloat( config.GetVarValue( 'AutoLoot', 'AutoLootRadius' ), 0.0 ) != 5.0 )
	{
		config.SetVarValue( 'AutoLoot', 'AutoLootRadius', "5.0" );
		changed = true;
	}
	if ( changed )
	{
		theGame.SaveUserSettings();
	}
}
