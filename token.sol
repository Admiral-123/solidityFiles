// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
// contracts/token/ERC20/IERC20.sol

contract CUtoken is ERC20 {
    constructor(uint x) ERC20("Nickel", "NKL") {
        _mint(msg.sender, x);
    }
}