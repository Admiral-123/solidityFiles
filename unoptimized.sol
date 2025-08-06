// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Token {
    mapping(address => uint256) public balances;
    mapping(uint256 => address) public holders;
    uint256 public totalSupply;
    uint256 public holderId = 0;

    event Transfer(address indexed from, address indexed to, uint256 amount);

    constructor(uint256 _initialSupply) {
        totalSupply = _initialSupply;
        balances[msg.sender] = _initialSupply;

        holders[holderId] = msg.sender;
        holderId++;
    }

    function transfer(address _to, uint256 _amount) external {
        require(balances[msg.sender] >= _amount, "Insufficient balance");

        balances[msg.sender] -= _amount;
        balances[_to] += _amount;

        // Check if recipient is a new holder
        if (!isHolder(_to)) {
            holders[holderId] = _to;
            holderId++;
        }

        emit Transfer(msg.sender, _to, _amount);
    }

    function isHolder(address _address) internal view returns (bool) {
        for (uint256 i = 0; i < holderId; i++) {
            if (holders[i] == _address) {
                return true;
            }
        }
        return false;
    }

    // ✅ Return the list of holder addresses as an array
    function getHolders() external view returns (address[] memory) {
        address[] memory holderList = new address[](holderId);
        for (uint256 i = 0; i < holderId; i++) {
            holderList[i] = holders[i];
        }
        return holderList;
    }
}
