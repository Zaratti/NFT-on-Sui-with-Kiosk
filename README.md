## Zara NFT and Kiosk Project
### In the zaranft.move:
This is the main NFT factory. It sets up a type of NFT brand called "ZARANFT" and defines what each NFT looks like — an NFT card with an ID, Name, Rarity level (e.g., super rare at 500), Description, Image link, and even a wallet balance inside it.
There is a setup function (fun init) that prepares how these NFTs show up in wallets or apps, like adding labels for name and pic.
The key part is the function "mint_to_sender" — it acts like pressing a button, to create a new NFT with your details and sends it straight to your account. It also shouts out an emit event like "NFTMinted!" so that apps can notice.

### In the kiosk.move:
This is like a shop or vending machine marketplace for selling/trading those NFTs. It defines a "Zart" shop/store space (similar to an NFT) with name, image, and balance. This provide rules for transferring the NFT safely,like requiring a payment of 0.1 SUI (that is 100 million mist, tiniest Sui units) to buy one, or it throws an error with "NOT_ENOUGH".

Functions here create policies (like store rules), add custom rules, handle payments, and confirm sales. It's for making a marketplace where NFTs can't just be given away for free, you gotta pay up!
Together, they're a starter kit: Make NFTs in one file(zaranft), sell them with rules in the kiosk(kiosk).

### Setting up the Development Environment:
Command: sui client active-address. (This showed my address as 0x14022f8a1040328f7d9cd064fa55b5c111a0d8e6de503b0ecb94a5a8aed00872)

Command: sui client active-env. (This showed my environment/network to be testnet). If you are not on testnet, you can switch to testnet.
Command: sui client switch --network testnet.

### In the terminal, to create or use a wallet: 
Command: sui client addresses (My active address was shown)

In the terminal, to check address balance, I typed 
Command: sui client balance (which showed balances for Sui mist and Zaracoin)


### Build & Fix Code:
Run the command: sui move build, in the terminal of your project folder. If any tiny warnings or errors pop (like use imports), tweak them, ensure all use statements are clean. Once it builds clean, we are golden. This confirms the code compiles without issues.

### Publish the Package to Testnet:
Command: sui client publish --gas-budget 100000000 (that's 0.1 SUI — adjust if needed).

This deployed the code as a smart contract on testnet.
Note the output: It will give a Package ID (long hex like 0xabc...). Save it, we will need it for minting. Also, spot the Publisher ID when we expand to kiosks later.

Go to https://suiscan.xyz, at the top tabs, click on Mainnet, under the Public Nodes, select by clicking on Suiscan Testnet node, enter this address: 0x14022f8a1040328f7d9cd064fa55b5c111a0d8e6de503b0ecb94a5a8aed00872, to view the published coin and NFT's under Assets

### Minting the First NFT:
Use the CLI to call the mint function.
Command: sui client call --package <YOUR_PACKAGE_ID> --module zaranft --function mint_to_sender --type-args 0x2::sui::SUI --args '"MyCoolNFT"' '"Epic rare card"' '"https://example.com/image.png"' --gas-budget 50000000
(Arguments are name of NFT, description, URL as strings—Sui auto-converts to bytes. Rarity's hardcoded at 500, we can customize later).

- sui client call --package 0xd1a0cdf6b502b53850e37b18d3dc3879b7e085ff2a29c82a2612f1b45d4e56cf --module zaranft --function mint_to_sender --type-args 0x2::sui::SUI --args "OzigbuetNjoku" "Appreciation card" "https://pmexpressng.com/wp-content/uploads/2025/05/IMG-20250502-WA0304.jpg" --gas-budget 50000000 

Check success in output, then view your NFT: sui client objects or use a [testnet explorer](https://rpc-testnet.suiscan.xyz/) to search your address.

### Test Transfer/Kiosk:
When mint works, Call create_policy from kiosk.move to set up trading rules (use Publisher ID from publish step). The Create Policy sets up Transfer Policy to allow minting a Zart shop NFT and transferring that NFT. Minting a Zart NFT and simulating a paid transfer. This tests the full flow.
sui client call --package <YOUR_PACKAGE_ID> --module kiosk --function create_policy --args <PUBLISHER_OBJECT_ID> --gas-budget 50000000

sui client call --package 0xd1a0cdf6b502b53850e37b18d3dc3879b7e085ff2a29c82a2612f1b45d4e56cf --module kiosk --function create_policy --args 0x3028acb6cababfb361c1139117125c13aad60469e1e27534eb32a4769a748d96 --gas-budget 50000000

After the Create Policy succeeds, we will go ahead to mint a Zart shop NFT. Zart NFTs as rare digital cards we mint (create) with mint_nft. The create_policy does not help with minting the cards at all, minting is standalone and just spits out a new Zart shop NFT with name, URL, and zero balance. But once minted, create_policy sets up "transfer rules" for moving those cards around, like requiring a 0.1 SUI payment (which from the pay function is 100_000_000 mist). It creates a TransferPolicy (the shared object at 0xee57e400...) and a TransferPolicyCap (owned by you at 0xf9ac7350...), which act like a gatekeeper: Apps or users must follow the Rule (added via add_rule) to trade Zart NFTs safely, preventing free giveaways or scams. In the kiosk code/module, this enables a "shop" where Zart NFT trades happen with fees, making minting more useful because now we can sell what we mint!

- sui client call --package 0xd1a0cdf6b502b53850e37b18d3dc3879b7e085ff2a29c82a2612f1b45d4e56cf --module kiosk --function mint_nft --args "ZartNFTTest" "https://zaratti.github.io/imagOnec.png" --gas-budget 50000000

Find the Zart Object ID in sui client objects (type: 0xd1a0...::kiosk::Zart).
To test a transfer, you’d need a Coin<SUI> object (e.g., 0x3b99e45a... from your list) and a TransferRequest. This is complex for CLI, so let’s save it for a frontend.

### What's next:
Use Sui TypeScript SDK to build a quick web app: Dependingon your system capacity, Install via npm i @mysten/sui, connect to testnet, query your wallet/NFTs, and display transfers (e.g., via signAndExecuteTransactionBlock for pay/confirm). It's way better for seeing flows(CLI is raw text), SDK lets you add charts/UI for demoing to stakeholders. Redirect to suiscan.xyz for basic view in the meantime.

### Add Rule to Policy:
Use your TransferPolicyCap (0xf9ac7350...) and TransferPolicy (0xee57e400...): 

sui client call --package 0xd1a0cdf6b502b53850e37b18d3dc3879b7e085ff2a29c82a2612f1b45d4e56cf --module kiosk --function add_rule --args 0xee57e4000d25db564a7845bfd69742b915cf5f295002c8aba24bd666ec3a10de 0xf9ac7350d1b816eb8ba3cbf2be5285511976a92d8c1b91a2b2d7ee7c45ef7fe2 --gas-budget 50000000

### Risks & Mitigations:
Gas fees might fail if budget is low(less than 100 million mist), bump it up. If sui move publish shows errors, double-check code indents (Move is strict/picky). Track everything in a doc for the team.
What to Do After? Ship it! Once minted, screenshot the NFT in your wallet, share for feedback. 
Next sprint: Add real images/metadata, build a simple web app frontend (using Sui's typescript SDK), or integrate with a marketplace.

### More About ZaraNFT:
Use this [link](https://zaratti.github.io) to reach Zaratti for development/engineering roles and more about Sui and the Sui ecosystem. You can fork this code as a guide on creating your Sui NFT and setting a Kiosk marketplace. Do not forget to star!