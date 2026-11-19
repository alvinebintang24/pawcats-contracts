// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract PawCatsToken is ERC20 {
    uint256 public constant TOTAL_SUPPLY = 1_000_000_000 * 10 ** 18;

    constructor(address initialOwner) ERC20("PawCats Token", "PAW") {
        require(initialOwner != address(0), "owner zero");
        _mint(initialOwner, TOTAL_SUPPLY);
    }
}
