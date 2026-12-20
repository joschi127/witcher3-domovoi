// Domovoi: fill free sockets of equipped, long-lived gear with runes (swords) and glyphs (armour).
// Inserted runes cannot be taken out without loss, so Domovoi only fills empty sockets,
// never replaces anything, and only on gear that will stay for a while.
// "Balanced" choice: the most valuable rune or glyph Geralt carries (greater before normal
// before lesser), which keeps the choice simple and predictable.

function Domovoi_SocketSlots() : array< EEquipmentSlots >
{
	var slots : array< EEquipmentSlots >;

	slots.PushBack( EES_SteelSword );
	slots.PushBack( EES_SilverSword );
	slots.PushBack( EES_Armor );
	slots.PushBack( EES_Gloves );
	slots.PushBack( EES_Pants );
	slots.PushBack( EES_Boots );
	return slots;
}

// Gear that stays: magic quality or better, or at most 3 levels below Geralt.
function Domovoi_IsLongLived( witcher : W3PlayerWitcher, inv : CInventoryComponent, item : SItemUniqueId ) : bool
{
	if ( inv.GetItemQuality( item ) >= 3 )
	{
		return true;
	}
	return inv.GetItemLevel( item ) >= witcher.GetLevel() - 3;
}

function Domovoi_BestUpgrade( inv : CInventoryComponent, upgradeTag : name ) : SItemUniqueId
{
	var items : array< SItemUniqueId >;
	var best : SItemUniqueId;
	var bestPrice, price, i : int;

	best = GetInvalidUniqueId();
	items = inv.GetItemsByTag( upgradeTag );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		if ( inv.ItemHasTag( items[i], 'Quest' ) || inv.ItemHasTag( items[i], 'NoShow' ) )
		{
			continue;
		}
		price = inv.GetItemPrice( items[i] );
		if ( !inv.IsIdValid( best ) || price > bestPrice )
		{
			best = items[i];
			bestPrice = price;
		}
	}
	return best;
}

function Domovoi_FillSockets( report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var inv : CInventoryComponent;
	var slots : array< EEquipmentSlots >;
	var gear, upgrade : SItemUniqueId;
	var upgradeTag : name;
	var s, free, guard : int;
	var upgradeName : string;

	witcher = GetWitcherPlayer();
	inv = witcher.GetInventory();
	slots = Domovoi_SocketSlots();

	for ( s = 0; s < slots.Size(); s += 1 )
	{
		if ( !witcher.GetItemEquippedOnSlot( slots[s], gear ) || !inv.IsIdValid( gear ) )
		{
			continue;
		}
		if ( !Domovoi_IsLongLived( witcher, inv, gear ) )
		{
			continue;
		}
		if ( slots[s] == EES_SteelSword || slots[s] == EES_SilverSword )
		{
			upgradeTag = 'WeaponUpgrade';
		}
		else
		{
			upgradeTag = 'ArmorUpgrade';
		}

		free = inv.GetItemEnhancementSlotsCount( gear ) - inv.GetItemEnhancementCount( gear );
		for ( guard = 0; free > 0 && guard < 3; guard += 1 )
		{
			upgrade = Domovoi_BestUpgrade( inv, upgradeTag );
			if ( !inv.IsIdValid( upgrade ) )
			{
				break;
			}
			upgradeName = Domovoi_ItemDisplayName( inv, upgrade );
			if ( !inv.EnhanceItemScript( gear, upgrade ) )
			{
				break;
			}
			report.Add( "Set " + upgradeName + " into " + Domovoi_ItemDisplayName( inv, gear ) + "." );
			free = inv.GetItemEnhancementSlotsCount( gear ) - inv.GetItemEnhancementCount( gear );
		}
	}
}

function Domovoi_BoolText( value : bool ) : string
{
	if ( value )
	{
		return "yes";
	}
	return "no";
}

// Diagnostics (hidden switch DomovoiDiagnostics): log every rune and glyph Geralt carries with
// its price and attributes, to refine the choice later.
function Domovoi_DumpUpgrades()
{
	var inv : CInventoryComponent;
	var items : array< SItemUniqueId >;
	var attributes : array< name >;
	var i, j : int;
	var line : string;

	inv = thePlayer.GetInventory();
	items = inv.GetItemsByCategory( 'upgrade' );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		attributes.Clear();
		inv.GetItemAttributes( items[i], attributes );
		line = NameToString( inv.GetItemName( items[i] ) ) + " price=" + inv.GetItemPrice( items[i] )
			+ " weapon=" + Domovoi_BoolText( inv.ItemHasTag( items[i], 'WeaponUpgrade' ) )
			+ " armor=" + Domovoi_BoolText( inv.ItemHasTag( items[i], 'ArmorUpgrade' ) ) + " attrs=";
		for ( j = 0; j < attributes.Size(); j += 1 )
		{
			line += NameToString( attributes[j] ) + ",";
		}
		LogChannel( 'Domovoi', line );
	}
}

// Names and prices of all runes and glyphs Geralt carries (for the automated test).
function Domovoi_UpgradeSummary() : string
{
	var inv : CInventoryComponent;
	var items : array< SItemUniqueId >;
	var i : int;
	var text : string;

	inv = thePlayer.GetInventory();
	items = inv.GetItemsByCategory( 'upgrade' );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		text += NameToString( inv.GetItemName( items[i] ) ) + " (" + inv.GetItemPrice( items[i] ) + "); ";
	}
	return text;
}
