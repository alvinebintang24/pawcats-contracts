// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

interface IPixelCats {
    function totalMinted() external view returns (uint256);
}

contract PixelCatsJobs is Ownable, ReentrancyGuard {
    IERC721 public immutable nft;
    address public treasury;

    struct Job {
        uint256 tokenId;
        address client;
        address holder;
        uint256 amount; // escrow (wei)
        bytes32 briefHash;
        bool released;
        bool cancelled;
    }

    uint256 public nextJobId = 1;
    mapping(uint256 => Job) public jobs;
    mapping(uint256 => uint256) public jobsDone; // per tokenId

    mapping(address => uint256) public pendingWages;
    uint256 public poolDust;

    event JobCreated(uint256 indexed jobId, uint256 indexed tokenId, address indexed client, uint256 amount);
    event JobReleased(uint256 indexed jobId, uint256 indexed tokenId, uint256 holderShare, uint256 poolShare, uint256 treasuryShare);
    event JobCancelled(uint256 indexed jobId, uint256 indexed tokenId, uint256 refund);
    event WagesWithdrawn(address indexed holder, uint256 amount);
    event PoolClaimed(uint256 indexed tokenId, address indexed owner, uint256 amount);
    event PoolFunded(uint256 amount);

    constructor(address nftAddress, address treasuryAddress, address initialOwner) Ownable(initialOwner) {
        require(nftAddress != address(0), "NFT kosong");
        require(treasuryAddress != address(0), "Treasury kosong");
        nft = IERC721(nftAddress);
        treasury = treasuryAddress;
    }

    // ---------------- Job Board ----------------

    function hire(uint256 tokenId, bytes32 briefHash) external payable returns (uint256 jobId) {
        require(msg.value > 0, "Tarif harus > 0");
        address holder = nft.ownerOf(tokenId);
        jobId = nextJobId++;
        jobs[jobId] = Job({
            tokenId: tokenId,
            client: msg.sender,
            holder: holder,
            amount: msg.value,
            briefHash: briefHash,
            released: false,
            cancelled: false
        });
        emit JobCreated(jobId, tokenId, msg.sender, msg.value);
    }

    function release(uint256 jobId) external nonReentrant {
        Job storage j = jobs[jobId];
        require(j.amount > 0 && !j.released && !j.cancelled, "Job tidak aktif");
        require(msg.sender == j.client, "Hanya klien");

        j.released = true;
        uint256 amount = j.amount;
        uint256 holderShare = (amount * 70) / 100;
        uint256 poolShare = (amount * 20) / 100;
        uint256 treasuryShare = amount - holderShare - poolShare;

        pendingWages[j.holder] += holderShare;
        _addToPool(poolShare);
        (bool ok, ) = payable(treasury).call{value: treasuryShare}("");
        require(ok, "Transfer treasury gagal");

        jobsDone[j.tokenId] += 1;
        emit JobReleased(jobId, j.tokenId, holderShare, poolShare, treasuryShare);
    }

    function cancel(uint256 jobId) external nonReentrant {
        Job storage j = jobs[jobId];
        require(j.amount > 0 && !j.released && !j.cancelled, "Job tidak aktif");
        require(msg.sender == j.client, "Hanya klien");

        j.cancelled = true;
        uint256 amount = j.amount;
        (bool ok, ) = payable(j.client).call{value: amount}("");
        require(ok, "Refund gagal");
        emit JobCancelled(jobId, j.tokenId, amount);
    }

    // ---------------- Pool ----------------

    function _addToPool(uint256 amount) internal {
        if (amount == 0) return;
        uint256 supply = IPixelCats(address(nft)).totalMinted();
        if (supply == 0) {
            poolDust += amount;
            return;
        }
        uint256 total = amount + poolDust;
        uint256 per = total / supply;
        poolDust = total - per * supply;
        if (per == 0) return;
        poolPerTokenAcc += per;
        poolFundedTotal += per * supply;
        emit PoolFunded(amount);
    }

    uint256 public poolPerTokenAcc;
    uint256 public poolFundedTotal;
    mapping(uint256 => uint256) public poolClaimedAcc;

    function poolPending(uint256 tokenId) public view returns (uint256) {
        return poolPerTokenAcc - poolClaimedAcc[tokenId];
    }

    function claimPool(uint256 tokenId) external nonReentrant {
        require(nft.ownerOf(tokenId) == msg.sender, "Bukan pemilik kucing");
        uint256 amt = poolPending(tokenId);
        require(amt > 0, "Tidak ada pool");
        poolClaimedAcc[tokenId] = poolPerTokenAcc;
        (bool ok, ) = payable(msg.sender).call{value: amt}("");
        require(ok, "Klaim pool gagal");
        emit PoolClaimed(tokenId, msg.sender, amt);
    }

    function depositPool() external payable {
        _addToPool(msg.value);
    }

    // ---------------- Wages ----------------

    function withdrawWages() external nonReentrant {
        uint256 amt = pendingWages[msg.sender];
        require(amt > 0, "Tidak ada wages");
        pendingWages[msg.sender] = 0;
        (bool ok, ) = payable(msg.sender).call{value: amt}("");
        require(ok, "Tarik wages gagal");
        emit WagesWithdrawn(msg.sender, amt);
    }

    // ---------------- Rank ----------------

    /// @notice 0 = Kitten, 1 = Stray (3+ job), 2 = Hunter (10+), 3 = Alpha (25+).
    function rankOf(uint256 tokenId) external view returns (uint8) {
        uint256 d = jobsDone[tokenId];
        if (d >= 25) return 3;
        if (d >= 10) return 2;
        if (d >= 3) return 1;
        return 0;
    }

    function setTreasury(address newTreasury) external onlyOwner {
        require(newTreasury != address(0), "Treasury kosong");
        treasury = newTreasury;
    }
}
