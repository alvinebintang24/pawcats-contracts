// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

interface IPool {
    function depositPool() external payable;
}

contract PixelCatsMarket is Ownable, ReentrancyGuard {
    IERC721 public immutable nft;
    address public treasury;
    address public pool;

    struct Listing {
        address seller;
        uint256 price;
        bool active;
    }

    mapping(uint256 => Listing) public listings;

    event Listed(uint256 indexed tokenId, address indexed seller, uint256 price);
    event Delisted(uint256 indexed tokenId, address indexed seller);
    event Sold(uint256 indexed tokenId, address indexed seller, address indexed buyer, uint256 price, uint256 poolShare, uint256 treasuryShare);

    constructor(address nftAddress, address treasuryAddress, address poolAddress, address initialOwner) Ownable(initialOwner) {
        require(nftAddress != address(0), "NFT kosong");
        require(treasuryAddress != address(0), "Treasury kosong");
        require(poolAddress != address(0), "Pool kosong");
        nft = IERC721(nftAddress);
        treasury = treasuryAddress;
        pool = poolAddress;
    }

    function list(uint256 tokenId, uint256 price) external {
        require(price > 0, "Harga harus > 0");
        require(nft.ownerOf(tokenId) == msg.sender, "Bukan pemilik kucing");
        require(
            nft.isApprovedForAll(msg.sender, address(this)) || nft.getApproved(tokenId) == address(this),
            "Market belum di-approve"
        );
        listings[tokenId] = Listing({seller: msg.sender, price: price, active: true});
        emit Listed(tokenId, msg.sender, price);
    }

    function delist(uint256 tokenId) external {
        Listing storage l = listings[tokenId];
        require(l.active && l.seller == msg.sender, "Bukan listing kamu");
        l.active = false;
        emit Delisted(tokenId, msg.sender);
    }

    function buy(uint256 tokenId) external payable nonReentrant {
        Listing storage l = listings[tokenId];
        require(l.active, "Tidak dijual");
        require(msg.value == l.price, "BNB tidak pas");
        require(nft.ownerOf(tokenId) == l.seller, "Listing basi: pemilik berubah");

        address seller = l.seller;
        uint256 price = l.price;
        l.active = false;

        uint256 poolShare = price / 100; // 1%
        uint256 treasuryShare = price / 100; // 1%
        uint256 sellerShare = price - poolShare - treasuryShare; // 98%

        nft.transferFrom(seller, msg.sender, tokenId);

        (bool ok1, ) = payable(seller).call{value: sellerShare}("");
        require(ok1, "Bayar penjual gagal");
        (bool ok2, ) = payable(treasury).call{value: treasuryShare}("");
        require(ok2, "Bayar treasury gagal");
        IPool(pool).depositPool{value: poolShare}();

        emit Sold(tokenId, seller, msg.sender, price, poolShare, treasuryShare);
    }

    function setTreasury(address newTreasury) external onlyOwner {
        require(newTreasury != address(0), "Treasury kosong");
        treasury = newTreasury;
    }

    function setPool(address newPool) external onlyOwner {
        require(newPool != address(0), "Pool kosong");
        pool = newPool;
    }
}
