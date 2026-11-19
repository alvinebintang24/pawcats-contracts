// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface IPool {
    function depositPool() external payable;
}

contract PixelCatsPhase2Final is ERC721, Ownable, ReentrancyGuard {
    using Strings for uint256;

    uint256 public constant MAX_SUPPLY = 5000;     // total supply Fase 2 FINAL
    uint256 public constant MAX_PER_WALLET = 10;
    uint256 public constant FREE_PER_WALLET = 2;

    string private _baseTokenURI;

    bool public mintActive = false;
    uint256 public price;

    address public treasury;
    address public pool;

    mapping(address => uint256) public mintedPerWallet;
    mapping(address => uint256) public pendingReferrals;

    uint256 private _remaining;
    mapping(uint256 => uint256) private _idPool; // slot -> tokenId (0 = slot+1)
    uint256 private _mintNonce;

    event MintOpened();
    event MintClosed();
    event BaseURIUpdated(string newBaseURI);
    event PriceUpdated(uint256 newPrice);
    event Phase2Minted(address indexed buyer, uint256 quantity, uint256 totalPaid, address indexed referrer, uint256 referrerShare, uint256 poolShare, uint256 treasuryShare);
    event Phase2TokenMinted(address indexed buyer, uint256 indexed tokenId);
    event ReferralWithdrawn(address indexed referrer, uint256 amount);

    constructor(
        string memory initialBaseURI,
        address initialOwner,
        address treasuryAddress,
        address poolAddress,
        uint256 initialPrice
    ) ERC721("Pixel Cats Phase 2", "PCAT2") Ownable(initialOwner) {
        require(treasuryAddress != address(0), "Treasury kosong");
        _baseTokenURI = initialBaseURI;
        treasury = treasuryAddress;
        pool = poolAddress;
        price = initialPrice;
        _remaining = MAX_SUPPLY;
    }

    function _drawTokenId(address minter) internal returns (uint256) {
        uint256 r = uint256(
            keccak256(
                abi.encodePacked(
                    block.prevrandao,
                    blockhash(block.number - 1),
                    minter,
                    _mintNonce,
                    _remaining,
                    address(this)
                )
            )
        ) % _remaining;
        _mintNonce++;
        uint256 picked = _idPool[r];
        if (picked == 0) picked = r + 1;
        uint256 lastIdx = _remaining - 1;
        uint256 lastId = _idPool[lastIdx];
        if (lastId == 0) lastId = lastIdx + 1;
        _idPool[r] = lastId;
        _remaining--;
        return picked;
    }

    function mint(uint256 quantity, address referrer) external payable nonReentrant {
        require(mintActive, "Mint belum dibuka");
        require(quantity > 0, "Jumlah harus minimal 1");
        require(
            mintedPerWallet[msg.sender] + quantity <= MAX_PER_WALLET,
            "Melebihi batas per wallet"
        );
        require(quantity <= _remaining, "Supply habis");
        uint256 total = mintCost(msg.sender, quantity);
        require(msg.value == total, "BNB tidak pas");

        mintedPerWallet[msg.sender] += quantity;
        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = _drawTokenId(msg.sender);
            _safeMint(msg.sender, tokenId);
            emit Phase2TokenMinted(msg.sender, tokenId);
        }

        uint256 referrerShare;
        uint256 poolShare;
        uint256 treasuryShare;
        if (total > 0) {
            bool hasRef = referrer != address(0) && referrer != msg.sender;
            referrerShare = hasRef ? (total * 20) / 100 : 0;
            poolShare = (total * 30) / 100;
            treasuryShare = total - referrerShare - poolShare;

            if (hasRef) {
                pendingReferrals[referrer] += referrerShare;
            }
            if (pool != address(0)) {
                IPool(pool).depositPool{value: poolShare}();
            } else {
                treasuryShare += poolShare;
                poolShare = 0;
            }
            (bool ok, ) = payable(treasury).call{value: treasuryShare}("");
            require(ok, "Bayar treasury gagal");
        }

        emit Phase2Minted(msg.sender, quantity, total, referrerShare > 0 ? referrer : address(0), referrerShare, poolShare, treasuryShare);
    }

    function withdrawReferral() external nonReentrant {
        uint256 amt = pendingReferrals[msg.sender];
        require(amt > 0, "Tidak ada saldo referral");
        pendingReferrals[msg.sender] = 0;
        (bool ok, ) = payable(msg.sender).call{value: amt}("");
        require(ok, "Tarik referral gagal");
        emit ReferralWithdrawn(msg.sender, amt);
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(to != address(0), "Alamat tujuan kosong");
        require(quantity > 0, "Jumlah harus minimal 1");
        require(quantity <= _remaining, "Supply habis");
        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = _drawTokenId(to);
            _safeMint(to, tokenId);
            emit Phase2TokenMinted(to, tokenId);
        }
    }

    function setMintActive(bool active) external onlyOwner {
        mintActive = active;
        if (active) {
            emit MintOpened();
        } else {
            emit MintClosed();
        }
    }

    function setPrice(uint256 newPrice) external onlyOwner {
        price = newPrice;
        emit PriceUpdated(newPrice);
    }

    function setPool(address newPool) external onlyOwner {
        pool = newPool;
    }

    function setTreasury(address newTreasury) external onlyOwner {
        require(newTreasury != address(0), "Treasury kosong");
        treasury = newTreasury;
    }

    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
        emit BaseURIUpdated(newBaseURI);
    }

    function freeRemaining(address wallet) public view returns (uint256) {
        uint256 minted = mintedPerWallet[wallet];
        return minted >= FREE_PER_WALLET ? 0 : FREE_PER_WALLET - minted;
    }

    function mintCost(address wallet, uint256 quantity) public view returns (uint256) {
        uint256 freeQty = quantity <= freeRemaining(wallet) ? quantity : freeRemaining(wallet);
        return price * (quantity - freeQty);
    }

    function totalMinted() public view returns (uint256) {
        return MAX_SUPPLY - _remaining;
    }

    function remainingSupply() public view returns (uint256) {
        return _remaining;
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        string memory base = _baseURI();
        if (bytes(base).length == 0) {
            return "";
        }
        return string(abi.encodePacked(base, tokenId.toString(), ".json"));
    }
}
