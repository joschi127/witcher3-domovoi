// Domovoi: at a merchant, offer once to sell surplus items, the same way the game's own
// "Sell all junk" does it. Nothing is marked in advance and nothing is stored in the save:
// the list is worked out fresh each time the merchant's window opens.
//
// Surplus: junk, and common or master crafted gear (quality 1 and 2) that is worse than the
// equipped piece of the same slot. Never: magic, relic or witcher items, quest or NoDrop items,
// equipped items, set pieces, socketed items, Gwent cards, the Bear pelt (a recipe needs it)
// and anything worth more than the value guard.

function Domovoi_IsProtected( inv : CInventoryComponent, item : SItemUniqueId ) : bool
{
	var witcher : W3PlayerWitcher;

	witcher = GetWitcherPlayer();
	if ( inv.ItemHasTag( item, 'Quest' ) || inv.ItemHasTag( item, 'NoDrop' ) || inv.ItemHasTag( item, 'NoShow' ) )
	{
		return true;
	}
	if ( witcher.IsItemEquipped( item ) || inv.IsItemSetItem( item ) )
	{
		return true;
	}
	if ( inv.GetItemQuality( item ) >= 3 || inv.GetItemEnhancementCount( item ) > 0 )
	{
		return true;
	}
	if ( inv.GetItemCategory( item ) == 'gwint' || inv.GetItemName( item ) == 'Bear pelt' )
	{
		return true;
	}
	return inv.GetItemPrice( item ) > Domovoi_ValueGuard();
}

// Gear that is worse than what Geralt or Roach wears in the same slot.
function Domovoi_IsWorseThanEquipped( inv : CInventoryComponent, item : SItemUniqueId ) : bool
{
	var witcher : W3PlayerWitcher;
	var horse : W3HorseManager;
	var equipped : SItemUniqueId;
	var slot : EEquipmentSlots;

	witcher = GetWitcherPlayer();
	if ( inv.IsItemHorseItem( item ) )
	{
		horse = witcher.GetHorseManager();
		if ( !horse )
		{
			return false;
		}
		slot = inv.GetHorseSlotForItem( item );
		if ( slot == EES_HorseTrophy )
		{
			return false;
		}
		equipped = horse.GetItemInSlot( slot );
		if ( !horse.GetInventoryComponent().IsIdValid( equipped ) )
		{
			return false;
		}
		return Domovoi_GearScore( inv, item ) < Domovoi_GearScore( horse.GetInventoryComponent(), equipped );
	}

	if ( !Domovoi_IsGearCategory( inv.GetItemCategory( item ) ) )
	{
		return false;
	}
	slot = inv.GetSlotForItemId( item );
	if ( !witcher.GetItemEquippedOnSlot( slot, equipped ) || !inv.IsIdValid( equipped ) )
	{
		return false;
	}
	return Domovoi_GearScore( inv, item ) < Domovoi_GearScore( inv, equipped );
}

function Domovoi_IsSurplus( inv : CInventoryComponent, item : SItemUniqueId ) : bool
{
	if ( Domovoi_IsProtected( inv, item ) )
	{
		return false;
	}
	if ( inv.GetItemCategory( item ) == 'junk' )
	{
		return true;
	}
	return Domovoi_IsWorseThanEquipped( inv, item );
}

class CDomovoiSellPopup extends ConfirmationPopupData
{
	public var menuRef : CR4InventoryMenu;

	protected function OnUserAccept() : void
	{
		menuRef.Domovoi_SellSurplus();
	}

	protected function OnUserDecline() : void
	{
	}
}

@addField( CR4InventoryMenu )
var domovoiSellPopup : CDomovoiSellPopup;

// Surplus items this merchant buys, most valuable first; the estimated total comes back in total.
@addMethod( CR4InventoryMenu )
function Domovoi_SurplusItems( out total : int ) : array< SItemUniqueId >
{
	var inv, shopInv : CInventoryComponent;
	var items, result : array< SItemUniqueId >;
	var prices : array< int >;
	var i, j, price, swapPrice : int;
	var swapItem : SItemUniqueId;

	total = 0;
	inv = _playerInv.GetInventoryComponent();
	shopInv = _shopInv.GetInventoryComponent();
	inv.GetAllItems( items );
	for ( i = 0; i < items.Size(); i += 1 )
	{
		if ( !Domovoi_IsSurplus( inv, items[i] ) || !_playerInv.CanDrop( items[i] ) )
		{
			continue;
		}
		price = shopInv.GetInventoryItemPriceModified( inv.GetItem( items[i] ), true );
		if ( price <= 0 )
		{
			continue;
		}
		result.PushBack( items[i] );
		prices.PushBack( price );
		total += price * inv.GetItemQuantity( items[i] );
	}

	for ( i = 0; i < result.Size(); i += 1 )
	{
		for ( j = i + 1; j < result.Size(); j += 1 )
		{
			if ( prices[j] > prices[i] )
			{
				swapPrice = prices[i];
				prices[i] = prices[j];
				prices[j] = swapPrice;
				swapItem = result[i];
				result[i] = result[j];
				result[j] = swapItem;
			}
		}
	}
	return result;
}

@addMethod( CR4InventoryMenu )
function Domovoi_OfferToSell()
{
	var items : array< SItemUniqueId >;
	var total : int;

	if ( !_shopNpc || !_shopInv || !_playerInv || !Domovoi_IsOn( 'DomovoiSell' ) )
	{
		return;
	}
	if ( !GetWitcherPlayer() || thePlayer != GetWitcherPlayer() )
	{
		return;
	}
	if ( _shopInv.GetInventoryComponent().GetMoney() <= 0 )
	{
		return;
	}
	items = Domovoi_SurplusItems( total );
	if ( items.Size() == 0 )
	{
		return;
	}

	domovoiSellPopup = new CDomovoiSellPopup in this;
	domovoiSellPopup.menuRef = this;
	domovoiSellPopup.SetMessageTitle( "Domovoi" );
	domovoiSellPopup.SetMessageText( "Sell " + items.Size() + " surplus items for about " + total + " crowns?" );
	domovoiSellPopup.BlurBackground = true;
	RequestSubMenu( 'PopupMenu', domovoiSellPopup );
}

// Sells like the game's "Sell all junk": what the merchant buys, as long as the merchant has money.
@addMethod( CR4InventoryMenu )
function Domovoi_SellSurplus()
{
	var items : array< SItemUniqueId >;
	var inv, shopInv : CInventoryComponent;
	var newShopItem : SItemUniqueId;
	var i, total, price, quantity, sellQuantity, soldCount, earned : int;

	items = Domovoi_SurplusItems( total );
	inv = _playerInv.GetInventoryComponent();
	shopInv = _shopInv.GetInventoryComponent();

	for ( i = 0; i < items.Size(); i += 1 )
	{
		price = shopInv.GetInventoryItemPriceModified( inv.GetItem( items[i] ), true );
		if ( price <= 0 )
		{
			continue;
		}
		quantity = inv.GetItemQuantity( items[i] );
		sellQuantity = Min( quantity, shopInv.GetMoney() / price );
		if ( sellQuantity < 1 )
		{
			continue;
		}
		newShopItem = SellItem( items[i], sellQuantity );
		if ( quantity == sellQuantity )
		{
			InventoryRemoveItem( items[i] );
		}
		else
		{
			InventoryUpdateItem( items[i] );
		}
		ShopUpdateItem( newShopItem );
		soldCount += sellQuantity;
		earned += price * sellQuantity;
	}
	UpdatePlayerMoney();
	UpdateMerchantData();

	if ( soldCount > 0 && Domovoi_IsOn( 'DomovoiNotify' ) )
	{
		showNotification( "Domovoi: sold " + soldCount + " items for " + earned + " crowns." );
	}
}
