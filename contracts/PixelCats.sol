// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract PixelCats is ERC721, Ownable {
    using Strings for uint256;

    uint256 public constant MAX_SUPPLY = 500;     // total supply Pixel Cats
    uint256 public constant MAX_PER_WALLET = 2;
    // ===============================================================

    uint256 private _nextTokenId = 1;
    string private _baseTokenURI;

    bool public mintActive = false;

    mapping(address => uint256) public mintedPerWallet;

    event MintOpened();
    event MintClosed();
    event BaseURIUpdated(string newBaseURI);

    constructor(string memory initialBaseURI, address initialOwner)
        ERC721("Pixel Cats", "PCAT")
        Ownable(initialOwner)
    {
        _baseTokenURI = initialBaseURI;
    }

    function mint(uint256 quantity) external {
        require(mintActive, "Mint belum dibuka");
        require(quantity > 0, "Jumlah harus minimal 1");
        require(
            mintedPerWallet[msg.sender] + quantity <= MAX_PER_WALLET,
            "Melebihi batas per wallet"
        );
        require(
            totalMinted() + quantity <= MAX_SUPPLY,
            "Supply habis"
        );

        mintedPerWallet[msg.sender] += quantity;

        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = _nextTokenId;
            _nextTokenId++;
            _safeMint(msg.sender, tokenId);
        }
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(to != address(0), "Alamat tujuan kosong");
        require(quantity > 0, "Jumlah harus minimal 1");
        require(totalMinted() + quantity <= MAX_SUPPLY, "Supply habis");

        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = _nextTokenId;
            _nextTokenId++;
            _safeMint(to, tokenId);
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

    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
        emit BaseURIUpdated(newBaseURI);
    }

    function totalMinted() public view returns (uint256) {
        return _nextTokenId - 1;
    }

    function remainingSupply() public view returns (uint256) {
        return MAX_SUPPLY - totalMinted();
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
