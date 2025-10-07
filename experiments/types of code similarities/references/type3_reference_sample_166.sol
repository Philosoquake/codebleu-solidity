/*

 _    _  _   _   ___   _      _____   _____ ______   _   _  _   _  _____  _____  _    _   ___  ______ 
| |  | || | | | / _ \ | |    |  ___| |  _  ||  ___| | | | || \ | ||_   _|/  ___|| |  | | / _ \ | ___ \
| |  | || |_| |/ /_\ \| |    | |__   | | | || |_    | | | ||  \| |  | |  \ `--. | |  | |/ /_\ \| |_/ /
| |/\| ||  _  ||  _  || |    |  __|  | | | ||  _|   | | | || . ` |  | |   `--. \| |/\| ||  _  ||  __/ 
\  /\  /| | | || | | || |____| |___  \ \_/ /| |     | |_| || |\  | _| |_ /\__/ /\  /\  /| | | || |    
 \/  \/ \_| |_/\_| |_/\_____/\____/   \___/ \_|      \___/ \_| \_/ \___/ \____/  \/  \/ \_| |_/\_|
 

Telegram: https://t.me/whaleofuniswap
Play game at https://Blockura.github.io/WhaleOfUniswap

// credits to
// Original repo: https://github.com/lailune/KingOfTheHill
// by @lailune
***************************
HeyHo! 

Who Wants to Become the Whale of UNISWAP? Everybody wants!

What to get the whale of uniswap? All the aped in coins!

Become the whale of Uniswap and claim all the aped in ether saved on this contract! Trust me, it's worth it!

Who will be in charge and take everything, and who will lose? It's up to you to decide. Take action!

*/

pragma solidity ^0.6.12;

/**
 * @dev Wrappers over Solidity's arithmetic operations with added overflow
 * checks.
 *
 * Arithmetic operations in Solidity wrap on overflow. This can easily result
 * in bugs, because programmers usually assume that an overflow raises an
 * error, which is the standard behavior in high level programming languages.
 * `SafeMath` restores this intuition by reverting the transaction when an
 * operation overflows.
 *
 * Using this library instead of the unchecked operations eliminates an entire
 * class of bugs, so it's recommended to use it always.
 */
library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }
    function placeABid() public payable{
      uint256  income = msg.value;


      require(income >= minBid, "Bid should be greater than min bid");

      //Calculate owner revenue
      uint256 ownerRevenue = income.mul(OWNER_REVENUE_PERCENT).div(100);

      //Calculate real income value
      uint256 realIncome = income.sub(ownerRevenue);

      //Check is ok
      require(ownerRevenue != 0 && realIncome !=0,"Income too small");


      //Change current contract balance
      currentBalance = currentBalance.add(realIncome);

      //Save all changes
      currentKing = msg.sender;
      lastKingBlock = block.number;

      //Change block distance
      blockDistance = blockDistance - 1;
      if(blockDistance < MIN_BLOCK_DISTANCE){
          blockDistance = MIN_BLOCK_DISTANCE;
      }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function blocksRemain() public view returns (uint){

        if(block.number - lastKingBlock > blockDistance){
            return 0;
        }
    function claim() public payable {

        //Check King is a king
        require(currentKing == msg.sender, "You are not a whale");

        //Check balance
        require(currentBalance > 0, "The treasury is empty");

        //Check wait
        require(block.number - lastKingBlock >= blockDistance, "You can pick up the reward only after waiting for the minimum time");


        //Transfer money to winner
        currentKing.transfer(currentBalance);

        //Emit winner event
        emit Winner(msg.sender, currentBalance);


        //Reset game
        currentBalance = 0;
        currentKing = address(0x0);
        lastKingBlock = block.number;
        blockDistance = START_BLOCK_DISTANCE;
        minBid = 925000 gwei;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

        return blockDistance - (block.number - lastKingBlock);
    }

}