// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.4.0
pragma solidity 0.8.30;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract TokenERC20 is ERC20, Ownable{
    
    constructor(address initialOwner) 
        ERC20("StasCoin", "STC") 
        Ownable(initialOwner)
        {}

    function mint(address to, uint256 amount) public {
        if (to == address(0)) {
            revert ERC20InvalidReceiver(address(0));
            }
        _update(address(0), to, amount);  
    }

}

contract ShopERC20 {
    IERC20 public token;
    address payable public owner;
    event BoughtToken(uint256 _amount, address indexed _buyer);
    event SoldToken(uint256 _amount, address indexed _seller);

    constructor() {
        token = new TokenERC20(address(this));
        owner = payable(msg.sender);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "not an owner!");
        _;
    }

    function sellToken(uint256 _amount) external {
        require(
            _amount > 0 && 
            token.balanceOf(msg.sender) >= _amount, 
            "Incorrect amount!"
        );

        uint256 allowance =  token.allowance(msg.sender, address(this));

        require(allowance >= _amount, "Incorrect allowance!");

        token.transferFrom(msg.sender, address(this), _amount);

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Transfer failed"); 

        emit SoldToken(_amount, msg.sender);
    }

    receive() external payable {
        uint256 tokenToBuy = msg.value;
        require(tokenToBuy > 0, "Zero funds!");

        require(token.balanceOf(address(this)) >= tokenToBuy, "Not enough funds!");

        token.transfer(msg.sender, tokenToBuy);
        emit BoughtToken(tokenToBuy, msg.sender);
    }
}

contract TokenERC721 is ERC721, Ownable {
    constructor(address initialOwner)
        ERC721("MyNFT", "MNT")
        Ownable(initialOwner)
        {}

    function _baseURI() internal pure override returns (string memory) {
        return "\"https://mynft\"";
    }

    function safeMint(address to, uint256 tokenId) public onlyOwner {
        _safeMint(to, tokenId);
    }
}