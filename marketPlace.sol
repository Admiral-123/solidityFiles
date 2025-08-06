// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "hardhat/console.sol";   // to console data(output)

contract TokenMarketPlace is Ownable {

using SafeERC20 for IERC20;     // using safeERC20 library for all IERC20 variable in code
using SafeMath for uint256;     // using SafeMath library for all uint256 variable in code

//  x.add(y); means x+y

uint256 public tokenPrice = 2e16 wei; // 0.02 ether per GLD token    (2e16= 2*10^16)
uint256 public sellerCount = 1;
uint256 public buyerCount=1;
uint256 public prevAdjustedRatio;

IERC20 public gldToken;

event TokenPriceUpdated(uint256 newPrice);
event TokenBought(address indexed buyer, uint256 amount, uint256 totalCost);
event TokenSold(address indexed seller, uint256 amount, uint256 totalEarned);
event TokensWithdrawn(address indexed owner, uint256 amount);
event EtherWithdrawn(address indexed owner, uint256 amount);
event CalculateTokenPrice(uint256 priceToPay);


constructor(address _gldToken) Ownable(msg.sender)  /* calling constructor of  Ownable   contract */
{

    gldToken = IERC20( _gldToken);

}

/*

its like

x=4
x= x*2 
x=8*2



*/

// Updated logic for token price calculation with safeguards
function adjustTokenPriceBasedOnDemand() public {
   
   uint marketDemandRatio = buyerCount.mul(1e18).div(sellerCount);    // buyerCount*(10^18)/sellerCount

   //   if ratio >1 then more demand else less demand

   uint smoothingFactor = 1e18;      //    to control fluctuation

   uint adjustedRatio = (marketDemandRatio.add(smoothingFactor)).div(2);




    if(adjustedRatio!=prevAdjustedRatio){

    // only do execute the downward code when there is a change in adjustedRatio

   prevAdjustedRatio=adjustedRatio;
   uint newTokenPrice= tokenPrice.mul(adjustedRatio).div(1e18);
   uint minPrice=   2e16;
   if(newTokenPrice<minPrice){
    tokenPrice=minPrice;
   }
   tokenPrice=newTokenPrice;

   }


}

// Buy tokens from the marketplace
function buyGLDToken(uint256 _amountOfToken) public payable {
    require(msg.value>=calculateTokenPrice(_amountOfToken), "insufficient bal");
    require(gldToken.balanceOf(address(this))>_amountOfToken, "not enough token");

    bool success = gldToken.transfer(msg.sender, _amountOfToken);
    require(success, "failed transaction");

    buyerCount+=1;
   
}

function calculateTokenPrice(uint _amountOfToken) public view  returns (uint) {

    
    require(_amountOfToken>0,"amount token is less than 0");
    

    uint amountToPay= _amountOfToken.mul(tokenPrice).div(1e18); // every 10^18 rep. 1 token so we divide _amountOfToken to 1e18 so we get the correct amount of token
    return(amountToPay);

    
}

// Sell tokens back to the marketplace
function sellGLDToken(uint256 amountOfToken) public {

    require(gldToken.balanceOf(msg.sender)>= amountOfToken, "invalid amount of token");

    uint toReturn = calculateTokenPrice(amountOfToken);
    require(address(this).balance>=toReturn,"not enough balance in market place");

    sellerCount+=1;

    gldToken.safeTransferFrom(msg.sender, address(this), amountOfToken);


    payable(msg.sender).transfer(toReturn);
    
}

// Owner can withdraw excess tokens from the contract
function withdrawTokens(uint256 amount) public onlyOwner {

    require(gldToken.balanceOf(address(this))>= amount, "insufficient amount of token");

    gldToken.safeTransferFrom(address(this), msg.sender, amount);
    
    emit TokensWithdrawn(msg.sender, amount);
    
   
}

// Owner can withdraw accumulated Ether from the contract
function withdrawEther(uint256 amount) public onlyOwner {


    require(address(this).balance>=amount, "insufficient ether");

   payable(msg.sender).transfer(amount); 
}
}