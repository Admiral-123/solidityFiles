// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


contract memoryExample{
    function storeAtMemory() public pure {
        uint256 valueToStore = 1;
        assembly {
            // store the val 1 at memory location 0x00
            mstore(0x00, valueToStore)
        }
    }

}