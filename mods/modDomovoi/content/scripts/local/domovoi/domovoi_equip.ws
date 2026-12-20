// Domovoi: equip the best gear for Geralt and Roach.

function Domovoi_GearSlots() : array< EEquipmentSlots >
{
	var slots : array< EEquipmentSlots >;

	slots.PushBack( EES_SteelSword );
	slots.PushBack( EES_SilverSword );
	slots.PushBack( EES_Armor );
	slots.PushBack( EES_Gloves );
	slots.PushBack( EES_Pants );
	slots.PushBack( EES_Boots );
	slots.PushBack( EES_RangedWeapon );
	return slots;
}

// Only witcher gear: no secondary weapons (axes, clubs), masks, bolts or trinkets.
function Domovoi_IsGearCategory( category : name ) : bool
{
	return category == 'steelsword' || category == 'silversword' || category == 'crossbow'
		|| category == 'armor' || category == 'gloves' || category == 'pants' || category == 'boots';
}

// Items Domovoi never moves: quest items, hidden items and items Geralt cannot wear.
function Domovoi_IsUntouchable( inv : CInventoryComponent, item : SItemUniqueId ) : bool
{
	return inv.ItemHasTag( item, 'Quest' ) || inv.ItemHasTag( item, 'NoShow' ) || inv.ItemHasTag( item, 'PlayerUnwearable' );
}

// An equipped witcher set piece is only replaced by a better piece of the same set,
// so set bonuses stay intact.
function Domovoi_KeepsSet( inv : CInventoryComponent, current : SItemUniqueId, candidate : SItemUniqueId ) : bool
{
	if ( !inv.IsItemSetItem( current ) )
	{
		return true;
	}
	return inv.IsItemSetItem( candidate ) && inv.DetectTagOfASet( candidate ) == inv.DetectTagOfASet( current );
}

// With character development on, armour of the weight the build's school rewards counts as
// 20 % better, so another weight is only worn when it is clearly stronger or nothing fits.
function Domovoi_EquipScore( inv : CInventoryComponent, item : SItemUniqueId ) : float
{
	var stat : float;
	var armorType : EArmorType;

	stat = Domovoi_GearScore( inv, item );
	if ( !Domovoi_IsOn( 'DomovoiCharacter' ) || !inv.IsIdValid( item ) )
	{
		return stat;
	}
	armorType = inv.GetArmorType( item );
	if ( armorType == Domovoi_BuildArmorType() )
	{
		return stat * 1.2;
	}
	return stat;
}

function Domovoi_EquipBest( report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var inv : CInventoryComponent;
	var slots : array< EEquipmentSlots >;
	var items : array< SItemUniqueId >;
	var best : array< SItemUniqueId >;
	var bestStat : array< float >;
	var current : SItemUniqueId;
	var slot : EEquipmentSlots;
	var i, s : int;
	var stat : float;
	var hasCurrent : bool;

	witcher = GetWitcherPlayer();
	inv = witcher.GetInventory();
	slots = Domovoi_GearSlots();

	for ( s = 0; s < slots.Size(); s += 1 )
	{
		best.PushBack( GetInvalidUniqueId() );
		bestStat.PushBack( 0 );
	}

	inv.GetAllItems( items );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		if ( witcher.IsItemEquipped( items[i] ) || Domovoi_IsUntouchable( inv, items[i] ) )
		{
			continue;
		}
		if ( !Domovoi_IsGearCategory( inv.GetItemCategory( items[i] ) ) || inv.IsItemSecondaryWeapon( items[i] ) )
		{
			continue;
		}
		if ( !witcher.HasRequiredLevelToEquipItem( items[i] ) )
		{
			continue;
		}
		slot = inv.GetSlotForItemId( items[i] );
		s = slots.FindFirst( slot );
		if ( s < 0 )
		{
			continue;
		}
		stat = Domovoi_EquipScore( inv, items[i] );
		if ( stat > bestStat[s] )
		{
			best[s] = items[i];
			bestStat[s] = stat;
		}
	}

	for ( s = 0; s < slots.Size(); s += 1 )
	{
		if ( !inv.IsIdValid( best[s] ) )
		{
			continue;
		}
		hasCurrent = witcher.GetItemEquippedOnSlot( slots[s], current ) && inv.IsIdValid( current );
		// An axe or club in the steel sword slot always makes way for a sword.
		if ( hasCurrent && !inv.IsItemSecondaryWeapon( current ) )
		{
			if ( bestStat[s] <= Domovoi_EquipScore( inv, current ) )
			{
				continue;
			}
			if ( !Domovoi_KeepsSet( inv, current, best[s] ) )
			{
				continue;
			}
		}
		if ( witcher.EquipItem( best[s], slots[s] ) )
		{
			report.Add( "Equipped " + Domovoi_ItemDisplayName( inv, best[s] ) + "." );
		}
	}
}

// Roach: saddle, saddlebags and blinders by their main stat; a trophy only into an empty slot.
function Domovoi_EquipHorse( report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var horse : W3HorseManager;
	var inv, horseInv : CInventoryComponent;
	var items : array< SItemUniqueId >;
	var current, moved : SItemUniqueId;
	var slot : EEquipmentSlots;
	var i : int;
	var stat, currentStat : float;
	var bestSaddle, bestBag, bestBlinders, firstTrophy : SItemUniqueId;
	var bestSaddleStat, bestBagStat, bestBlindersStat : float;
	var candidates : array< SItemUniqueId >;
	var candidateSlots : array< EEquipmentSlots >;
	var itemLabel : string;

	witcher = GetWitcherPlayer();
	horse = witcher.GetHorseManager();
	if ( !horse )
	{
		return;
	}
	inv = witcher.GetInventory();
	horseInv = horse.GetInventoryComponent();

	bestSaddle = GetInvalidUniqueId();
	bestBag = GetInvalidUniqueId();
	bestBlinders = GetInvalidUniqueId();
	firstTrophy = GetInvalidUniqueId();

	inv.GetAllItems( items );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		if ( !inv.IsItemHorseItem( items[i] ) || Domovoi_IsUntouchable( inv, items[i] ) )
		{
			continue;
		}
		slot = inv.GetHorseSlotForItem( items[i] );
		stat = Domovoi_GearScore( inv, items[i] );
		if ( slot == EES_HorseSaddle && stat > bestSaddleStat )
		{
			bestSaddle = items[i];
			bestSaddleStat = stat;
		}
		else if ( slot == EES_HorseBag && stat > bestBagStat )
		{
			bestBag = items[i];
			bestBagStat = stat;
		}
		else if ( slot == EES_HorseBlinders && stat > bestBlindersStat )
		{
			bestBlinders = items[i];
			bestBlindersStat = stat;
		}
		else if ( slot == EES_HorseTrophy && !inv.IsIdValid( firstTrophy ) )
		{
			firstTrophy = items[i];
		}
	}

	candidates.PushBack( bestSaddle );
	candidateSlots.PushBack( EES_HorseSaddle );
	candidates.PushBack( bestBag );
	candidateSlots.PushBack( EES_HorseBag );
	candidates.PushBack( bestBlinders );
	candidateSlots.PushBack( EES_HorseBlinders );
	candidates.PushBack( firstTrophy );
	candidateSlots.PushBack( EES_HorseTrophy );

	for ( i = 0; i < candidates.Size(); i += 1 )
	{
		if ( !inv.IsIdValid( candidates[i] ) )
		{
			continue;
		}
		current = horse.GetItemInSlot( candidateSlots[i] );
		if ( horseInv.IsIdValid( current ) )
		{
			if ( candidateSlots[i] == EES_HorseTrophy )
			{
				continue;
			}
			currentStat = Domovoi_GearScore( horseInv, current );
			if ( Domovoi_GearScore( inv, candidates[i] ) <= currentStat )
			{
				continue;
			}
		}
		itemLabel = Domovoi_ItemDisplayName( inv, candidates[i] );
		moved = horse.MoveItemToHorse( candidates[i], 1 );
		if ( horseInv.IsIdValid( moved ) )
		{
			horse.EquipItem( moved );
			report.Add( "Roach now wears " + itemLabel + "." );
		}
	}
}
