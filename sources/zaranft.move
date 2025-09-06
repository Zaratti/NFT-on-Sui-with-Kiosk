/*
/// Module: zaranft
/// module zaranft::zaranft;
*/

// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions

module zaranft::zaranft {
    use std::string::{utf8, String};
    use sui::url::Url; // work with URLs
    use sui::balance::Balance; // work with balances
    use sui::event;
    use sui::package;
    use sui::display;
    use sui::sui::SUI;

    public struct ZARANFT has drop {}

    public struct ZARANFT_NFT<phantom T> has key, store {
        id: UID,
        name: String,
        rarity: u64,
        description: String,
        url: Url,
        balance: Balance<T>
    }

    public struct NFTMinted has copy, drop {
        rarity: u64,
        nft_name: String,
        description: String,
        url: Url,
    }

 

    fun init(otw: ZARANFT, ctx: &mut TxContext) {
        let keys = vector[
            utf8(b"name"),
            utf8(b"description"),
            utf8(b"image_url"),
            utf8(b"rarity"),
        ];
 
        let values = vector[
            utf8(b"{name}"),
            utf8(b"{description}"),
            utf8(b"{image_url}"),
            utf8(b"{rarity}"),
        ];
 
        let publisher = package::claim(otw, ctx);
 
        let mut display = display::new_with_fields<ZARANFT_NFT<SUI>> (
           &publisher, keys, values, ctx
        );
 
        display::update_version(&mut display);
 
        transfer::public_transfer(publisher, sui::tx_context::sender(ctx));
        transfer::public_transfer(display, sui::tx_context::sender(ctx));
    }

    #[allow(lint(self_transfer))]
    public fun mint_to_sender<T>(
        name: vector<u8>,
        description: vector<u8>,
        url: vector<u8>,
        ctx: &mut TxContext,
    ) {
        let nft = ZARANFT_NFT<T> {
            id: object::new(ctx),
            name: utf8(name),
            rarity: 500,
            description: utf8(description),
            url: sui::url::new_unsafe_from_bytes(url),
            balance: sui::balance::zero<T>(), // Initialize with zero balance
        };

        event::emit(NFTMinted {
            rarity: 500,
            nft_name: nft.name,
            description: nft.description,
            url: nft.url,
        });
    
        transfer::public_transfer(nft, sui::tx_context::sender(ctx));
    }
}

