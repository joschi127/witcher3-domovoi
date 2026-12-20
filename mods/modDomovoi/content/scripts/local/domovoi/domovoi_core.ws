// Domovoi: the house spirit that keeps Geralt's inventory in order.
// Core: settings access, the tidy-up run and its report.
// Domovoi only does what the player could do by hand; it changes no game rules.

// ---------------------------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------------------------

// A switch that was never saved reads back as "": it counts as on.
function Domovoi_IsOn( option : name ) : bool
{
	return theGame.GetInGameConfigWrapper().GetVarValue( 'Domovoi', option ) != "false";
}

// Hidden switches that are off unless set (diagnostics).
function Domovoi_IsSet( option : name ) : bool
{
	return theGame.GetInGameConfigWrapper().GetVarValue( 'Domovoi', option ) == "true";
}

function Domovoi_ValueGuard() : int
{
	var value : string;

	// OPTIONS store the option index: 0 = 500, 1 = 200.
	value = theGame.GetInGameConfigWrapper().GetVarValue( 'Domovoi', 'DomovoiValueGuard' );
	if ( value == "1" || value == "200" )
	{
		return 200;
	}
	return 500;
}

// ---------------------------------------------------------------------------------------------
// Report
// ---------------------------------------------------------------------------------------------

class CDomovoiReport
{
	public var lines : array< string >;

	public function Add( line : string )
	{
		lines.PushBack( line );
	}

	public function IsEmpty() : bool
	{
		return lines.Size() == 0;
	}

	public function Text() : string
	{
		var text : string;
		var i : int;

		for ( i = 0; i < lines.Size(); i += 1 )
		{
			if ( i > 0 )
			{
				text += "<br>";
			}
			text += lines[i];
		}
		return text;
	}
}

function Domovoi_Notify( text : string )
{
	if ( !Domovoi_IsOn( 'DomovoiNotify' ) || text == "" )
	{
		return;
	}
	// The game's HUD message module, one message per line: unlike the notification popup
	// (fixed in the bottom-left corner), it shows each line in full and can be moved
	// (for example in VR with the HUD editor). Messages wait until the HUD is visible again.
	thePlayer.DisplayHudMessage( "Domovoi: " + text );
}

function Domovoi_NotifyReport( report : CDomovoiReport )
{
	var i : int;

	if ( !Domovoi_IsOn( 'DomovoiNotify' ) )
	{
		return;
	}
	for ( i = 0; i < report.lines.Size(); i += 1 )
	{
		thePlayer.DisplayHudMessage( "Domovoi: " + report.lines[i] );
	}
}

function Domovoi_ItemDisplayName( inv : CInventoryComponent, item : SItemUniqueId ) : string
{
	return GetLocStringByKeyExt( inv.GetItemLocalizedNameByUniqueID( item ) );
}

// ---------------------------------------------------------------------------------------------
// When Domovoi may act
// ---------------------------------------------------------------------------------------------

// Only in normal gameplay as Geralt: not as Ciri, not in combat, dialogues, cutscenes,
// scenes, fades or loading screens.
function Domovoi_CanAct( out reason : string ) : bool
{
	var witcher : W3PlayerWitcher;

	witcher = GetWitcherPlayer();
	if ( !witcher || thePlayer != witcher )
	{
		reason = "only Geralt can be helped";
		return false;
	}
	if ( witcher.IsInCombat() )
	{
		reason = "not during combat";
		return false;
	}
	if ( theGame.IsDialogOrCutscenePlaying() || witcher.IsInNonGameplayCutscene() || witcher.IsInGameplayScene() )
	{
		reason = "not during dialogues or cutscenes";
		return false;
	}
	if ( theGame.IsBlackscreenOrFading() )
	{
		reason = "not now";
		return false;
	}
	return true;
}

// Quests can lock equipment changes; the inventory menu respects the same fact.
function Domovoi_EquipmentLocked() : bool
{
	return FactsQuerySum( "manual_equipment_changes_blocked" ) > 0;
}

// ---------------------------------------------------------------------------------------------
// Tidy up: equip, runes, alchemy
// ---------------------------------------------------------------------------------------------

// Returns what Domovoi did, or why it could not act (for the automated test).
function Domovoi_Tidy( silentIfNothing : bool ) : string
{
	var report : CDomovoiReport;
	var reason : string;

	if ( !Domovoi_CanAct( reason ) )
	{
		if ( !silentIfNothing )
		{
			Domovoi_Notify( "Cannot tidy up now: " + reason + "." );
		}
		return "cannot act: " + reason;
	}

	report = new CDomovoiReport in theGame;

	if ( !Domovoi_EquipmentLocked() )
	{
		if ( Domovoi_IsOn( 'DomovoiEquip' ) )
		{
			Domovoi_EquipBest( report );
		}
		if ( Domovoi_IsOn( 'DomovoiHorse' ) )
		{
			Domovoi_EquipHorse( report );
		}
		if ( Domovoi_IsOn( 'DomovoiRunes' ) )
		{
			Domovoi_FillSockets( report );
		}
	}
	if ( Domovoi_IsOn( 'DomovoiCharacter' ) )
	{
		Domovoi_DevelopCharacter( report );
	}
	if ( Domovoi_IsOn( 'DomovoiAlchemy' ) )
	{
		Domovoi_Brew( report );
	}

	if ( report.IsEmpty() )
	{
		if ( !silentIfNothing )
		{
			Domovoi_Notify( "Everything is in order." );
		}
		return "nothing to do";
	}
	Domovoi_NotifyReport( report );
	return report.Text();
}

// ---------------------------------------------------------------------------------------------
// How good an item is, for comparing items of the same slot
// ---------------------------------------------------------------------------------------------

// Swords and armour: the primary stat the inventory shows (damage or armour).
// Crossbows have no primary stat in the game: their level decides, then the price.
// Roach's gear: stamina for saddles, carry weight for saddlebags, fear resistance for blinders.
function Domovoi_GearScore( inv : CInventoryComponent, item : SItemUniqueId ) : float
{
	var label : string;
	var value : float;
	var slot : EEquipmentSlots;

	if ( !inv.IsIdValid( item ) )
	{
		return 0;
	}
	if ( inv.IsItemCrossbow( item ) )
	{
		return inv.GetItemLevel( item ) * 10000 + inv.GetItemPrice( item );
	}
	if ( inv.IsItemHorseItem( item ) )
	{
		slot = inv.GetHorseSlotForItem( item );
		if ( slot == EES_HorseSaddle )
		{
			value = CalculateAttributeValue( inv.GetItemAttributeValue( item, 'stamina' ) );
		}
		else if ( slot == EES_HorseBag )
		{
			value = CalculateAttributeValue( inv.GetItemAttributeValue( item, 'encumbrance' ) );
		}
		else if ( slot == EES_HorseBlinders )
		{
			value = CalculateAttributeValue( inv.GetItemAttributeValue( item, 'panic' ) );
		}
		if ( value == 0 )
		{
			value = inv.GetItemPrice( item ) / 10000.0;
		}
		return value;
	}
	inv.GetItemPrimaryStat( item, label, value );
	return value;
}
