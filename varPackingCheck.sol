// SPDX-License-Identifier: MIT
pragma solidity ^0.8;


contract hlo{
    // uint64 public x = 1;
    // uint64 public y = 2;
    // uint128 public z = 3;

    uint256 public x = 1;
    uint256 public y = 2;
    uint256 public z = 3;

// not assigned
// var packing - 83933 gas
// uint256 - 	51297 gas

// assigned non zero
// var packing - 	106730 gas 
// uint256 - 	117614 gas 

}
