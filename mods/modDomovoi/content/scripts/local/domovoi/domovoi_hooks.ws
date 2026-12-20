// Domovoi: where the mod hooks into the game. Annotations only, no replaced game files.
// Events are wrapped with the "function" keyword, as the 5.x annotation compiler expects.

// ---------------------------------------------------------------------------------------------
// Meditation: tidy up when Geralt sits down to meditate
// ---------------------------------------------------------------------------------------------

@wrapMethod( W3PlayerWitcherStateMeditation )
function OnEnterState( prevStateName : name )
{
	var result : bool;

	result = wrappedMethod( prevStateName );

	if ( prevStateName != 'MeditationWaiting' && Domovoi_IsOn( 'DomovoiOnMeditation' ) )
	{
		Domovoi_Tidy( true );
	}
	return result;
}

// Autosave when Geralt gets up from meditation (not when the clock merely passes time), as many
// games do after resting. The game's own autosave rules decide whether it can save now.
@wrapMethod( W3PlayerWitcherStateMeditation )
function OnLeaveState( nextStateName : name )
{
	var result : bool;

	result = wrappedMethod( nextStateName );

	if ( nextStateName != 'MeditationWaiting' && Domovoi_IsOn( 'DomovoiAutosave' ) )
	{
		theGame.RequestAutoSave( "Domovoi: meditation", false );
	}
	return result;
}

// ---------------------------------------------------------------------------------------------
// Game start or save load
// ---------------------------------------------------------------------------------------------

@wrapMethod( W3PlayerWitcher )
function OnSpawned( spawnData : SEntitySpawnData )
{
	var result : bool;

	result = wrappedMethod( spawnData );

	Domovoi_WriteDefaults();
	Domovoi_ApplyAutoLootRecommendations();
	// Marker for automated tests: shows that Domovoi compiled and ran. Saved once, together
	// with the first defaults.
	if ( theGame.GetInGameConfigWrapper().GetVarValue( 'Domovoi', 'DomovoiLoaded' ) != "true" )
	{
		theGame.GetInGameConfigWrapper().SetVarValue( 'Domovoi', 'DomovoiLoaded', "true" );
		theGame.SaveUserSettings();
	}
	if ( Domovoi_IsSet( 'DomovoiDiagnostics' ) )
	{
		Domovoi_DumpUpgrades();
	}
	return result;
}

// ---------------------------------------------------------------------------------------------
// Options menu: Domovoi's page
// ---------------------------------------------------------------------------------------------

@addField( CR4IngameMenu )
var domovoiTidyRequested : bool;

@wrapMethod( CR4IngameMenu )
function OnConfigUI()
{
	var result : bool;

	domovoiTidyRequested = false;
	Domovoi_WriteDefaults();
	Domovoi_SyncMirrorsFromGame();
	result = wrappedMethod();
	return result;
}

@wrapMethod( CR4IngameMenu )
function OnButtonClicked( groupId : int, optionName : name )
{
	if ( optionName == 'DomovoiTidyNow' )
	{
		domovoiTidyRequested = true;
		OnPlaySoundEvent( "gui_global_switch" );
		showNotification( "Domovoi will tidy up when you close the menu." );
		return true;
	}
	return wrappedMethod( groupId, optionName );
}

@wrapMethod( CR4IngameMenu )
function OnOptionValueChanged( groupId : int, optionName : name, optionValue : string )
{
	var result : bool;
	var gameOption, mirror : name;
	var groupName : name;

	result = wrappedMethod( groupId, optionName, optionValue );

	groupName = mInGameConfigWrapper.GetGroupName( groupId );
	if ( groupName == 'Domovoi' )
	{
		gameOption = Domovoi_MirroredOption( optionName );
		if ( gameOption != '' )
		{
			// Let the game's own handler apply the option and its side effects.
			OnOptionValueChanged( mInGameConfigWrapper.GetGroupIdx( "Accessibility" ), gameOption, optionValue );
		}
	}
	else if ( groupName == 'Accessibility' )
	{
		mirror = Domovoi_MirrorFor( optionName );
		if ( mirror != '' )
		{
			mInGameConfigWrapper.SetVarValue( 'Domovoi', mirror, optionValue );
		}
	}
	return result;
}

@wrapMethod( CR4IngameMenu )
function OnClosingMenu()
{
	var tidy, result : bool;

	tidy = domovoiTidyRequested;
	domovoiTidyRequested = false;

	result = wrappedMethod();

	Domovoi_ApplyAutoLootRecommendations();
	if ( tidy )
	{
		Domovoi_Tidy( false );
	}
	return result;
}

// ---------------------------------------------------------------------------------------------
// Merchant: offer to sell surplus items once when the trade window opens
// ---------------------------------------------------------------------------------------------

@wrapMethod( CR4InventoryMenu )
function OnConfigUI()
{
	var result : bool;

	result = wrappedMethod();
	Domovoi_OfferToSell();
	return result;
}

// ---------------------------------------------------------------------------------------------
// Automated test (hidden switch DomovoiTestTidy): tidy up once as soon as Domovoi may act after
// a load, and write the result to the hidden option DomovoiTestResult in the settings file.
// ---------------------------------------------------------------------------------------------

@addField( W3PlayerWitcher )
var domovoiTestDone : bool;

@wrapMethod( W3PlayerWitcher )
function OnPlayerTickTimer( deltaTime : float )
{
	var result : bool;
	var reason, text : string;
	var config : CInGameConfigWrapper;

	result = wrappedMethod( deltaTime );

	if ( !domovoiTestDone && Domovoi_IsSet( 'DomovoiTestTidy' ) && Domovoi_CanAct( reason ) )
	{
		domovoiTestDone = true;
		config = theGame.GetInGameConfigWrapper();
		text = Domovoi_Tidy( false );
		text += " | upgrades: " + Domovoi_UpgradeSummary();
		Domovoi_DumpSkills();
		config.SetVarValue( 'Domovoi', 'DomovoiTestResult', text );
		theGame.SaveUserSettings();
	}
	return result;
}

// ---------------------------------------------------------------------------------------------
// Inventory: a "Domovoi: tidy up" button hint (gamepad LT, keyboard T)
// ---------------------------------------------------------------------------------------------

// The left trigger is the only free gamepad button in the inventory (R3 sorts). The game uses
// it only on some items: hold to compare gear, and info on recipes and schematics; there it
// keeps its game function.
@addMethod( W3InventoryItemContext )
function Domovoi_UsesLeftTrigger() : bool
{
	var category : name;

	if ( !invComponentRef || !invComponentRef.IsIdValid( currentItemId ) )
	{
		return false;
	}
	if ( invComponentRef.CanBeCompared( currentItemId ) )
	{
		return true;
	}
	category = invComponentRef.GetItemCategory( currentItemId );
	return category == 'alchemy_recipe' || category == 'crafting_schematic';
}

@wrapMethod( CR4MenuBase )
function SetButtons()
{
	var binding : SKeyBinding;

	if ( (CR4InventoryMenu)this && Domovoi_IsOn( 'DomovoiInventoryButton' ) )
	{
		binding.Gamepad_NavCode = "gamepad_L2";
		binding.Keyboard_KeyCode = (int)IK_T;
		binding.LocalizationKey = "Domovoi: tidy up";
		binding.IsLocalized = true;
		binding.Enabled = true;
		m_defaultInputBindings.PushBack( binding );
	}
	wrappedMethod();
}

@wrapMethod( CR4InventoryMenu )
function OnInputHandled( NavCode : string, KeyCode : int, ActionId : int )
{
	var result : bool;
	var text : string;
	var itemContext : W3InventoryItemContext;

	itemContext = (W3InventoryItemContext)m_currentContext;
	if ( Domovoi_IsOn( 'DomovoiInventoryButton' )
		&& ( ( NavCode == "gamepad_L2" && !( itemContext && itemContext.Domovoi_UsesLeftTrigger() ) ) || KeyCode == (int)IK_T ) )
	{
		text = Domovoi_TidyInInventory();
		if ( Domovoi_IsSet( 'DomovoiTestTidy' ) )
		{
			theGame.GetInGameConfigWrapper().SetVarValue( 'Domovoi', 'DomovoiTestResult', "inventory button: " + text );
			theGame.SaveUserSettings();
		}
		return true;
	}
	result = wrappedMethod( NavCode, KeyCode, ActionId );
	return result;
}

// Tidy up while the inventory is open, then rebuild what it shows.
@addMethod( CR4InventoryMenu )
function Domovoi_TidyInInventory() : string
{
	var text : string;

	text = Domovoi_Tidy( false );
	UpdateData();
	UpdateAllItemData();
	UpdateHorsePaperdoll();
	OnPlaySoundEvent( "gui_global_switch" );
	return text;
}
