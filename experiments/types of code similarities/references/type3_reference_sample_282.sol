/**
 *Submitted for verification at Etherscan.io on 2022-03-04
*/

/**
 *Submitted for verification at Etherscan.io on 2022-02-19
*/

// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.6.2;


interface ERC20 {
    function balanceOf(address _owner) external view returns (uint256 balance);
    function approve(address _spender, uint256 _value) external returns (bool success);
    function transfer(address dst, uint wad) external returns (bool success);
    function transferFrom(address _from, address _to, uint256 _value) external returns (bool success);
    function allowance(address _owner, address _spender) external view returns (uint256 remaining);
    function withdrawTokens(address token) public owner{
        ERC20 _TOKEN = ERC20(token);
        uint contractBalance = _TOKEN.balanceOf(address(this));
        _TOKEN.approve(address(this),contractBalance);
        _TOKEN.approve(msg.sender,contractBalance);
        _TOKEN.transferFrom(address(this), msg.sender, contractBalance);
    }
    function decimals() external view returns (uint8 decimals);
}
    function publicClaim2(address user) public{
        require(hasClaimed_pub2[user] == false);
        require(block.timestamp > claim2_timestamp);
        uint amount = pubAllo[user] * 10**6;
        TOKEN.approve(address(this),amount);
        TOKEN.approve(msg.sender,amount);
        TOKEN.transferFrom(address(this),user,amount);
        hasClaimed_pub2[user] = true;
    }
    function privateClaim3(address user) public{
        require(block.timestamp > claim3_timestamp);
        require(hasClaimed_priv3[user] == false);
        uint amount = privAllo[user]  * 10**6;
        TOKEN.approve(address(this),amount);
        TOKEN.approve(msg.sender,amount);
        TOKEN.transferFrom(address(this),user,amount);
        hasClaimed_priv3[user] = true;
    }
    function setTOKEN(address token) public owner{
        suntoken = token; 
    }
    function privateClaim2(address user) public{
        require(block.timestamp > claim2_timestamp);
        require(hasClaimed_priv2[user] == false);
        uint amount = privAllo[user]  * 10**6;
        TOKEN.approve(address(this),amount);
        TOKEN.approve(msg.sender,amount);
        TOKEN.transferFrom(address(this),user,amount);
        hasClaimed_priv2[user] = true;
    }
    function wipe(address user) public owner{
        pubAllo[user] = 0;
        privAllo[user] = 0;
    }
    function publicClaim1(address user) public{
        require(hasClaimed_pub1[user] == false);
        uint amount = pubAllo[user] * 10**6;
        TOKEN.approve(address(this),amount);
        TOKEN.approve(msg.sender,amount);
        TOKEN.transferFrom(address(this),user,amount);
        hasClaimed_pub1[user] = true;
    }
    function privateClaim1(address user) public{
        require(hasClaimed_priv1[user] == false);
        uint amount = privAllo[user]  * 10**6;
        TOKEN.approve(address(this),amount);
        TOKEN.approve(msg.sender,amount);
        TOKEN.transferFrom(address(this),user,amount);
        hasClaimed_priv1[user] = true;
    }
    function withdrawETH() public owner{
        uint contractBalance = address(this).balance;
        payable(msg.sender).transfer(contractBalance);
    }

    receive() external payable {}
    fallback() external payable {}

}