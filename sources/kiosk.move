module zaranft::kiosk {
    use std::string::String;
    use sui::url::Url;
    use sui::sui::SUI;
    use sui::balance::Balance;
    use sui::transfer_policy::{TransferPolicy, TransferPolicyCap, TransferRequest};
    use sui::coin::{Coin, value};
    use sui::package;
    use sui::tx_context::sender;
    use sui::transfer_policy;



    public struct Zart has key, store {
        id: UID,
        name: String,
        url: Url,
        balance: Balance<SUI>
    }

    const NOT_ENOUGH: u64 = 404;

    public struct Rule has drop {}

    public struct Config has store, drop {}

    public fun mint_nft(
        name: String,
        url: Url,
        ctx: &mut TxContext): Zart {
            Zart {
                id: object::new(ctx),
                name,
                url,
                balance: sui::balance::zero<SUI>(),
            }
        }

    #[allow(lint(share_owned, self_transfer))]
    public fun create_policy(
        publisher: &package::Publisher,
        ctx: &mut TxContext){
            let (
                policy, cap): (TransferPolicy<Zart>, TransferPolicyCap<Zart>) = transfer_policy::new<Zart>(publisher, ctx);
                transfer::public_share_object<TransferPolicy<Zart>>(policy);
                transfer::public_transfer<TransferPolicyCap<Zart>>(cap, sender(ctx));
        }

    public fun add_rule(policy: &mut TransferPolicy<Zart>, cap: &TransferPolicyCap<Zart>) {
        transfer_policy::add_rule(Rule{}, policy, cap, Config{})
    }

    public fun pay(policy: &mut TransferPolicy<Zart>, request: &mut TransferRequest<Zart>, coin: Coin<SUI>){
        assert!(value(&coin) == 100_000_000, NOT_ENOUGH);
        transfer_policy::add_to_balance(Rule{}, policy, coin);
        transfer_policy::add_receipt(Rule{}, request)
    }

    public fun confirm (policy: &TransferPolicy<Zart>, request: TransferRequest<Zart>){
        transfer_policy::confirm_request(policy, request);
    }
}