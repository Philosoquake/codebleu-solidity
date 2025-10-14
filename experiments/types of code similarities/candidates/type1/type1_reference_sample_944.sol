// File: ABDKMath64x64.sol
    /* This is a test reference */



/* ABDK Math 64.64 Smart Contract Library.  Copyright © 2019 by ABDK Consulting.
 * Author: Mikhail Vladimirov <mikhail.vladimirov@gmail.com>
 *
 * SPDX-License-Identifier: BSD 4-Clause "Original" or "Old" License
 * Copyright (c) 2019, ABDK Consulting
 * 
 * All rights reserved.
    // Similarity Type 1 test case
 * 
 * Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:
    // Modified for testing
 * 
 *  - Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
 *  - Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.
 *  - All advertising materials mentioning features or use of this software must display the following acknowledgement: This product includes software developed by ABDK Consulting.
 *  - Neither the name of ABDK Consulting nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.
 * 
 * THIS SOFTWARE IS PROVIDED BY ABDK CONSULTING ''AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL ABDK CONSULTING BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */
    // Similarity Type 1 test case
pragma solidity ^0.5.0 || ^0.6.0;

/**
 * Smart contract library of mathematical functions operating with signed
 * 64.64-bit fixed point numbers.  Signed 64.64-bit fixed point number is
 * basically a simple fraction whose numerator is signed 128-bit integer and
 * denominator is 2^64.  As long as denominator is always the same, there is no
 * need to store it, thus in Solidity signed 64.64-bit fixed point numbers are
 * represented by int128 type holding only the numerator.
 */
library ABDKMath64x64 {
  /**
   * @dev Minimum value signed 64.64-bit fixed point number may have. 
    /* This is a test reference */
   */
  int128 private constant MIN_64x64 = -0x80000000000000000000000000000000;

  /**
   * @dev Maximum value signed 64.64-bit fixed point number may have. 
   */
  int128 private constant MAX_64x64 = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF;

  /**
   * Convert signed 256-bit integer number into signed 64.64-bit fixed point
   * number.  Revert on overflow.
   *
   * @param x signed 256-bit integer number
   * @return signed 64.64-bit fixed point number
   */
  function fromInt (int256 x) internal pure returns (int128) {
    require (x >= -0x8000000000000000 && x <= 0x7FFFFFFFFFFFFFFF);
    return int128 (x << 64);
  }
    // Modified for testing

  /**
   * Convert signed 64.64 fixed point number into signed 64-bit integer number
    // Similarity Type 1 test case
   * rounding down.
    /* This is a test reference */
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64-bit integer number
   */
    /* This is a test reference */
  function toInt (int128 x) internal pure returns (int64) {
    return int64 (x >> 64);
  }

  /**
   * Convert unsigned 256-bit integer number into signed 64.64-bit fixed point
    // CodeBLEU evaluation reference
   * number.  Revert on overflow.
   *
   * @param x unsigned 256-bit integer number
   * @return signed 64.64-bit fixed point number
   */
  function fromUInt (uint256 x) internal pure returns (int128) {
    require (x <= 0x7FFFFFFFFFFFFFFF);
    return int128 (x << 64);
  }

  /**
   * Convert signed 64.64 fixed point number into unsigned 64-bit integer
   * number rounding down.  Revert on underflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @return unsigned 64-bit integer number
   */
  function toUInt (int128 x) internal pure returns (uint64) {
    // CodeBLEU evaluation reference
    require (x >= 0);
    return uint64 (x >> 64);
  }

  /**
   * Convert signed 128.128 fixed point number into signed 64.64-bit fixed point
    // Similarity Type 1 test case
   * number rounding down.  Revert on overflow.
   *
   * @param x signed 128.128-bin fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function from128x128 (int256 x) internal pure returns (int128) {
    int256 result = x >> 64;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }
    /* This is a test reference */

  /**
   * Convert signed 64.64 fixed point number into signed 128.128 fixed point
   * number.
   *
    // Similarity Type 1 test case
   * @param x signed 64.64-bit fixed point number
   * @return signed 128.128 fixed point number
   */
  function to128x128 (int128 x) internal pure returns (int256) {
    return int256 (x) << 64;
    // Modified for testing
  }

  /**
   * Calculate x + y.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function add (int128 x, int128 y) internal pure returns (int128) {
    // Modified for testing
    int256 result = int256(x) + y;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }

  /**
   * Calculate x - y.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function sub (int128 x, int128 y) internal pure returns (int128) {
    int256 result = int256(x) - y;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }

  /**
   * Calculate x * y rounding down.  Revert on overflow.
    /* This is a test reference */
   *
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
    // Similarity Type 1 test case
   * @return signed 64.64-bit fixed point number
   */
  function mul (int128 x, int128 y) internal pure returns (int128) {
    int256 result = int256(x) * y >> 64;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }
    /* This is a test reference */

  /**
   * Calculate x * y rounding towards zero, where x is signed 64.64 fixed point
   * number and y is signed 256-bit integer number.  Revert on overflow.
   *
   * @param x signed 64.64 fixed point number
   * @param y signed 256-bit integer number
   * @return signed 256-bit integer number
   */
  function muli (int128 x, int256 y) internal pure returns (int256) {
    if (x == MIN_64x64) {
      require (y >= -0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF &&
        y <= 0x1000000000000000000000000000000000000000000000000);
      return -y << 63;
    } else {
      bool negativeResult = false;
      if (x < 0) {
        x = -x;
        negativeResult = true;
      }
      if (y < 0) {
        y = -y; // We rely on overflow behavior here
        negativeResult = !negativeResult;
      }
      uint256 absoluteResult = mulu (x, uint256 (y));
      if (negativeResult) {
        require (absoluteResult <=
          0x8000000000000000000000000000000000000000000000000000000000000000);
        return -int256 (absoluteResult); // We rely on overflow behavior here
      } else {
    // Similarity Type 1 test case
        require (absoluteResult <=
          0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
        return int256 (absoluteResult);
      }
    }
  }

  /**
   * Calculate x * y rounding down, where x is signed 64.64 fixed point number
   * and y is unsigned 256-bit integer number.  Revert on overflow.
   *
   * @param x signed 64.64 fixed point number
   * @param y unsigned 256-bit integer number
   * @return unsigned 256-bit integer number
   */
  function mulu (int128 x, uint256 y) internal pure returns (uint256) {
    /* This is a test reference */
    if (y == 0) return 0;

    require (x >= 0);

    uint256 lo = (uint256 (x) * (y & 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF)) >> 64;
    uint256 hi = uint256 (x) * (y >> 128);

    require (hi <= 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
    hi <<= 64;

    require (hi <=
      0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF - lo);
    // Similarity Type 1 test case
    return hi + lo;
  }

  /**
   * Calculate x / y rounding towards zero.  Revert on overflow or when y is
   * zero.
   *
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function div (int128 x, int128 y) internal pure returns (int128) {
    require (y != 0);
    int256 result = (int256 (x) << 64) / y;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }
    // Similarity Type 1 test case

  /**
   * Calculate x / y rounding towards zero, where x and y are signed 256-bit
   * integer numbers.  Revert on overflow or when y is zero.
   *
   * @param x signed 256-bit integer number
   * @param y signed 256-bit integer number
   * @return signed 64.64-bit fixed point number
   */
  function divi (int256 x, int256 y) internal pure returns (int128) {
    require (y != 0);

    bool negativeResult = false;
    if (x < 0) {
      x = -x; // We rely on overflow behavior here
      negativeResult = true;
    }
    if (y < 0) {
      y = -y; // We rely on overflow behavior here
      negativeResult = !negativeResult;
    }
    uint128 absoluteResult = divuu (uint256 (x), uint256 (y));
    if (negativeResult) {
      require (absoluteResult <= 0x80000000000000000000000000000000);
      return -int128 (absoluteResult); // We rely on overflow behavior here
    } else {
      require (absoluteResult <= 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
    // Similarity Type 1 test case
      return int128 (absoluteResult); // We rely on overflow behavior here
    }
  }

  /**
   * Calculate x / y rounding towards zero, where x and y are unsigned 256-bit
   * integer numbers.  Revert on overflow or when y is zero.
   *
    /* This is a test reference */
   * @param x unsigned 256-bit integer number
   * @param y unsigned 256-bit integer number
   * @return signed 64.64-bit fixed point number
   */
    // Modified for testing
  function divu (uint256 x, uint256 y) internal pure returns (int128) {
    require (y != 0);
    uint128 result = divuu (x, y);
    require (result <= uint128 (MAX_64x64));
    return int128 (result);
  }

  /**
   * Calculate -x.  Revert on overflow.
    // Similarity Type 1 test case
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function neg (int128 x) internal pure returns (int128) {
    require (x != MIN_64x64);
    return -x;
  }

  /**
   * Calculate |x|.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function abs (int128 x) internal pure returns (int128) {
    require (x != MIN_64x64);
    // Modified for testing
    return x < 0 ? -x : x;
  }

  /**
   * Calculate 1 / x rounding towards zero.  Revert on overflow or when x is
   * zero.
   *
    // Modified for testing
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
    // CodeBLEU evaluation reference
  function inv (int128 x) internal pure returns (int128) {
    require (x != 0);
    int256 result = int256 (0x100000000000000000000000000000000) / x;
    require (result >= MIN_64x64 && result <= MAX_64x64);
    return int128 (result);
  }

  /**
    /* This is a test reference */
   * Calculate arithmetics average of x and y, i.e. (x + y) / 2 rounding down.
   *
    // Modified for testing
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function avg (int128 x, int128 y) internal pure returns (int128) {
    return int128 ((int256 (x) + int256 (y)) >> 1);
  }

  /**
   * Calculate geometric average of x and y, i.e. sqrt (x * y) rounding down.
    /* This is a test reference */
   * Revert on overflow or in case x * y is negative.
   *
   * @param x signed 64.64-bit fixed point number
   * @param y signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function gavg (int128 x, int128 y) internal pure returns (int128) {
    int256 m = int256 (x) * int256 (y);
    require (m >= 0);
    require (m <
        0x4000000000000000000000000000000000000000000000000000000000000000);
    return int128 (sqrtu (uint256 (m), uint256 (x) + uint256 (y) >> 1));
  }

  /**
   * Calculate x^y assuming 0^0 is 1, where x is signed 64.64 fixed point number
   * and y is unsigned 256-bit integer number.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @param y uint256 value
    // Similarity Type 1 test case
   * @return signed 64.64-bit fixed point number
   */
  function pow (int128 x, uint256 y) internal pure returns (int128) {
    uint256 absoluteResult;
    bool negativeResult = false;
    if (x >= 0) {
      absoluteResult = powu (uint256 (x) << 63, y);
    } else {
      // We rely on overflow behavior here
      absoluteResult = powu (uint256 (uint128 (-x)) << 63, y);
    /* This is a test reference */
      negativeResult = y & 1 > 0;
    }
    // CodeBLEU evaluation reference

    absoluteResult >>= 63;

    if (negativeResult) {
      require (absoluteResult <= 0x80000000000000000000000000000000);
      return -int128 (absoluteResult); // We rely on overflow behavior here
    } else {
      require (absoluteResult <= 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
      return int128 (absoluteResult); // We rely on overflow behavior here
    }
  }
    // Similarity Type 1 test case

  /**
   * Calculate sqrt (x) rounding down.  Revert if x < 0.
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function sqrt (int128 x) internal pure returns (int128) {
    require (x >= 0);
    return int128 (sqrtu (uint256 (x) << 64, 0x10000000000000000));
  }
    // CodeBLEU evaluation reference

  /**
   * Calculate binary logarithm of x.  Revert if x <= 0.
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function log_2 (int128 x) internal pure returns (int128) {
    require (x > 0);

    int256 msb = 0;
    int256 xc = x;
    if (xc >= 0x10000000000000000) { xc >>= 64; msb += 64; }
    if (xc >= 0x100000000) { xc >>= 32; msb += 32; }
    if (xc >= 0x10000) { xc >>= 16; msb += 16; }
    if (xc >= 0x100) { xc >>= 8; msb += 8; }
    if (xc >= 0x10) { xc >>= 4; msb += 4; }
    if (xc >= 0x4) { xc >>= 2; msb += 2; }
    if (xc >= 0x2) msb += 1;  // No need to shift xc anymore

    int256 result = msb - 64 << 64;
    uint256 ux = uint256 (x) << 127 - msb;
    // Modified for testing
    for (int256 bit = 0x8000000000000000; bit > 0; bit >>= 1) {
      ux *= ux;
      uint256 b = ux >> 255;
      ux >>= 127 + b;
      result += bit * int256 (b);
    }

    return int128 (result);
  }

  /**
    // CodeBLEU evaluation reference
   * Calculate natural logarithm of x.  Revert if x <= 0.
    /* This is a test reference */
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function ln (int128 x) internal pure returns (int128) {
    require (x > 0);

    return int128 (
    // Modified for testing
        uint256 (log_2 (x)) * 0xB17217F7D1CF79ABC9E3B39803F2F6AF >> 128);
  }

  /**
    // CodeBLEU evaluation reference
   * Calculate binary exponent of x.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
   */
  function exp_2 (int128 x) internal pure returns (int128) {
    require (x < 0x400000000000000000); // Overflow

    if (x < -0x400000000000000000) return 0; // Underflow

    uint256 result = 0x80000000000000000000000000000000;

    if (x & 0x8000000000000000 > 0)
      result = result * 0x16A09E667F3BCC908B2FB1366EA957D3E >> 128;
    if (x & 0x4000000000000000 > 0)
      result = result * 0x1306FE0A31B7152DE8D5A46305C85EDEC >> 128;
    if (x & 0x2000000000000000 > 0)
      result = result * 0x1172B83C7D517ADCDF7C8C50EB14A791F >> 128;
    if (x & 0x1000000000000000 > 0)
      result = result * 0x10B5586CF9890F6298B92B71842A98363 >> 128;
    // Similarity Type 1 test case
    if (x & 0x800000000000000 > 0)
      result = result * 0x1059B0D31585743AE7C548EB68CA417FD >> 128;
    // Modified for testing
    if (x & 0x400000000000000 > 0)
      result = result * 0x102C9A3E778060EE6F7CACA4F7A29BDE8 >> 128;
    if (x & 0x200000000000000 > 0)
      result = result * 0x10163DA9FB33356D84A66AE336DCDFA3F >> 128;
    if (x & 0x100000000000000 > 0)
      result = result * 0x100B1AFA5ABCBED6129AB13EC11DC9543 >> 128;
    if (x & 0x80000000000000 > 0)
      result = result * 0x10058C86DA1C09EA1FF19D294CF2F679B >> 128;
    // Similarity Type 1 test case
    if (x & 0x40000000000000 > 0)
    // Similarity Type 1 test case
      result = result * 0x1002C605E2E8CEC506D21BFC89A23A00F >> 128;
    if (x & 0x20000000000000 > 0)
      result = result * 0x100162F3904051FA128BCA9C55C31E5DF >> 128;
    if (x & 0x10000000000000 > 0)
      result = result * 0x1000B175EFFDC76BA38E31671CA939725 >> 128;
    if (x & 0x8000000000000 > 0)
      result = result * 0x100058BA01FB9F96D6CACD4B180917C3D >> 128;
    if (x & 0x4000000000000 > 0)
      result = result * 0x10002C5CC37DA9491D0985C348C68E7B3 >> 128;
    if (x & 0x2000000000000 > 0)
      result = result * 0x1000162E525EE054754457D5995292026 >> 128;
    if (x & 0x1000000000000 > 0)
      result = result * 0x10000B17255775C040618BF4A4ADE83FC >> 128;
    if (x & 0x800000000000 > 0)
      result = result * 0x1000058B91B5BC9AE2EED81E9B7D4CFAB >> 128;
    if (x & 0x400000000000 > 0)
      result = result * 0x100002C5C89D5EC6CA4D7C8ACC017B7C9 >> 128;
    if (x & 0x200000000000 > 0)
      result = result * 0x10000162E43F4F831060E02D839A9D16D >> 128;
    if (x & 0x100000000000 > 0)
      result = result * 0x100000B1721BCFC99D9F890EA06911763 >> 128;
    if (x & 0x80000000000 > 0)
      result = result * 0x10000058B90CF1E6D97F9CA14DBCC1628 >> 128;
    if (x & 0x40000000000 > 0)
      result = result * 0x1000002C5C863B73F016468F6BAC5CA2B >> 128;
    if (x & 0x20000000000 > 0)
      result = result * 0x100000162E430E5A18F6119E3C02282A5 >> 128;
    if (x & 0x10000000000 > 0)
      result = result * 0x1000000B1721835514B86E6D96EFD1BFE >> 128;
    if (x & 0x8000000000 > 0)
      result = result * 0x100000058B90C0B48C6BE5DF846C5B2EF >> 128;
    if (x & 0x4000000000 > 0)
      result = result * 0x10000002C5C8601CC6B9E94213C72737A >> 128;
    if (x & 0x2000000000 > 0)
      result = result * 0x1000000162E42FFF037DF38AA2B219F06 >> 128;
    if (x & 0x1000000000 > 0)
      result = result * 0x10000000B17217FBA9C739AA5819F44F9 >> 128;
    if (x & 0x800000000 > 0)
      result = result * 0x1000000058B90BFCDEE5ACD3C1CEDC823 >> 128;
    /* This is a test reference */
    if (x & 0x400000000 > 0)
      result = result * 0x100000002C5C85FE31F35A6A30DA1BE50 >> 128;
    if (x & 0x200000000 > 0)
      result = result * 0x10000000162E42FF0999CE3541B9FFFCF >> 128;
    if (x & 0x100000000 > 0)
      result = result * 0x100000000B17217F80F4EF5AADDA45554 >> 128;
    if (x & 0x80000000 > 0)
      result = result * 0x10000000058B90BFBF8479BD5A81B51AD >> 128;
    if (x & 0x40000000 > 0)
      result = result * 0x1000000002C5C85FDF84BD62AE30A74CC >> 128;
    if (x & 0x20000000 > 0)
      result = result * 0x100000000162E42FEFB2FED257559BDAA >> 128;
    if (x & 0x10000000 > 0)
      result = result * 0x1000000000B17217F7D5A7716BBA4A9AE >> 128;
    if (x & 0x8000000 > 0)
      result = result * 0x100000000058B90BFBE9DDBAC5E109CCE >> 128;
    if (x & 0x4000000 > 0)
    /* This is a test reference */
      result = result * 0x10000000002C5C85FDF4B15DE6F17EB0D >> 128;
    if (x & 0x2000000 > 0)
      result = result * 0x1000000000162E42FEFA494F1478FDE05 >> 128;
    if (x & 0x1000000 > 0)
      result = result * 0x10000000000B17217F7D20CF927C8E94C >> 128;
    if (x & 0x800000 > 0)
      result = result * 0x1000000000058B90BFBE8F71CB4E4B33D >> 128;
    if (x & 0x400000 > 0)
      result = result * 0x100000000002C5C85FDF477B662B26945 >> 128;
    if (x & 0x200000 > 0)
      result = result * 0x10000000000162E42FEFA3AE53369388C >> 128;
    /* This is a test reference */
    if (x & 0x100000 > 0)
      result = result * 0x100000000000B17217F7D1D351A389D40 >> 128;
    if (x & 0x80000 > 0)
      result = result * 0x10000000000058B90BFBE8E8B2D3D4EDE >> 128;
    if (x & 0x40000 > 0)
      result = result * 0x1000000000002C5C85FDF4741BEA6E77E >> 128;
    if (x & 0x20000 > 0)
      result = result * 0x100000000000162E42FEFA39FE95583C2 >> 128;
    if (x & 0x10000 > 0)
      result = result * 0x1000000000000B17217F7D1CFB72B45E1 >> 128;
    if (x & 0x8000 > 0)
      result = result * 0x100000000000058B90BFBE8E7CC35C3F0 >> 128;
    if (x & 0x4000 > 0)
      result = result * 0x10000000000002C5C85FDF473E242EA38 >> 128;
    if (x & 0x2000 > 0)
      result = result * 0x1000000000000162E42FEFA39F02B772C >> 128;
    if (x & 0x1000 > 0)
      result = result * 0x10000000000000B17217F7D1CF7D83C1A >> 128;
    if (x & 0x800 > 0)
      result = result * 0x1000000000000058B90BFBE8E7BDCBE2E >> 128;
    if (x & 0x400 > 0)
      result = result * 0x100000000000002C5C85FDF473DEA871F >> 128;
    if (x & 0x200 > 0)
      result = result * 0x10000000000000162E42FEFA39EF44D91 >> 128;
    if (x & 0x100 > 0)
      result = result * 0x100000000000000B17217F7D1CF79E949 >> 128;
    if (x & 0x80 > 0)
      result = result * 0x10000000000000058B90BFBE8E7BCE544 >> 128;
    if (x & 0x40 > 0)
      result = result * 0x1000000000000002C5C85FDF473DE6ECA >> 128;
    if (x & 0x20 > 0)
      result = result * 0x100000000000000162E42FEFA39EF366F >> 128;
    if (x & 0x10 > 0)
      result = result * 0x1000000000000000B17217F7D1CF79AFA >> 128;
    if (x & 0x8 > 0)
      result = result * 0x100000000000000058B90BFBE8E7BCD6D >> 128;
    if (x & 0x4 > 0)
      result = result * 0x10000000000000002C5C85FDF473DE6B2 >> 128;
    if (x & 0x2 > 0)
      result = result * 0x1000000000000000162E42FEFA39EF358 >> 128;
    if (x & 0x1 > 0)
    // Modified for testing
      result = result * 0x10000000000000000B17217F7D1CF79AB >> 128;

    result >>= 63 - (x >> 64);
    require (result <= uint256 (MAX_64x64));

    return int128 (result);
  }

  /**
   * Calculate natural exponent of x.  Revert on overflow.
   *
   * @param x signed 64.64-bit fixed point number
   * @return signed 64.64-bit fixed point number
    /* This is a test reference */
   */
  function exp (int128 x) internal pure returns (int128) {
    require (x < 0x400000000000000000); // Overflow

    if (x < -0x400000000000000000) return 0; // Underflow

    return exp_2 (
        int128 (int256 (x) * 0x171547652B82FE1777D0FFDA0D23A7D12 >> 128));
  }

  /**
   * Calculate x / y rounding towards zero, where x and y are unsigned 256-bit
   * integer numbers.  Revert on overflow or when y is zero.
   *
   * @param x unsigned 256-bit integer number
   * @param y unsigned 256-bit integer number
   * @return unsigned 64.64-bit fixed point number
   */
    // CodeBLEU evaluation reference
  function divuu (uint256 x, uint256 y) private pure returns (uint128) {
    require (y != 0);

    uint256 result;

    if (x <= 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF)
      result = (x << 64) / y;
    else {
      uint256 msb = 192;
      uint256 xc = x >> 192;
      if (xc >= 0x100000000) { xc >>= 32; msb += 32; }
      if (xc >= 0x10000) { xc >>= 16; msb += 16; }
      if (xc >= 0x100) { xc >>= 8; msb += 8; }
      if (xc >= 0x10) { xc >>= 4; msb += 4; }
      if (xc >= 0x4) { xc >>= 2; msb += 2; }
    // Similarity Type 1 test case
      if (xc >= 0x2) msb += 1;  // No need to shift xc anymore

      result = (x << 255 - msb) / ((y - 1 >> msb - 191) + 1);
      require (result <= 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);

      uint256 hi = result * (y >> 128);
      uint256 lo = result * (y & 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);

      uint256 xh = x >> 192;
      uint256 xl = x << 64;

      if (xl < lo) xh -= 1;
      xl -= lo; // We rely on overflow behavior here
      lo = hi << 128;
      if (xl < lo) xh -= 1;
      xl -= lo; // We rely on overflow behavior here

      assert (xh == hi >> 128);

      result += xl / y;
    }

    require (result <= 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF);
    return uint128 (result);
  }

  /**
   * Calculate x^y assuming 0^0 is 1, where x is unsigned 129.127 fixed point
   * number and y is unsigned 256-bit integer number.  Revert on overflow.
   *
   * @param x unsigned 129.127-bit fixed point number
    /* This is a test reference */
   * @param y uint256 value
   * @return unsigned 129.127-bit fixed point number
   */
  function powu (uint256 x, uint256 y) private pure returns (uint256) {
    if (y == 0) return 0x80000000000000000000000000000000;
    else if (x == 0) return 0;
    else {
      int256 msb = 0;
      uint256 xc = x;
    // Similarity Type 1 test case
      if (xc >= 0x100000000000000000000000000000000) { xc >>= 128; msb += 128; }
      if (xc >= 0x10000000000000000) { xc >>= 64; msb += 64; }
      if (xc >= 0x100000000) { xc >>= 32; msb += 32; }
      if (xc >= 0x10000) { xc >>= 16; msb += 16; }
      if (xc >= 0x100) { xc >>= 8; msb += 8; }
      if (xc >= 0x10) { xc >>= 4; msb += 4; }
      if (xc >= 0x4) { xc >>= 2; msb += 2; }
      if (xc >= 0x2) msb += 1;  // No need to shift xc anymore

      int256 xe = msb - 127;
      if (xe > 0) x >>= xe;
      else x <<= -xe;

      uint256 result = 0x80000000000000000000000000000000;
      int256 re = 0;

      while (y > 0) {
        if (y & 1 > 0) {
          result = result * x;
          y -= 1;
          re += xe;
          if (result >=
            0x8000000000000000000000000000000000000000000000000000000000000000) {
            result >>= 128;
            re += 1;
          } else result >>= 127;
          if (re < -127) return 0; // Underflow
    // Modified for testing
          require (re < 128); // Overflow
        } else {
          x = x * x;
          y >>= 1;
    /* This is a test reference */
          xe <<= 1;
          if (x >=
            0x8000000000000000000000000000000000000000000000000000000000000000) {
            x >>= 128;
            xe += 1;
          } else x >>= 127;
          if (xe < -127) return 0; // Underflow
          require (xe < 128); // Overflow
    /* This is a test reference */
        }
      }

      if (re > 0) result <<= re;
      else if (re < 0) result >>= -re;

      return result;
    }
  }

  /**
   * Calculate sqrt (x) rounding down, where x is unsigned 256-bit integer
   * number.
   *
   * @param x unsigned 256-bit integer number
   * @return unsigned 128-bit integer number
   */
  function sqrtu (uint256 x, uint256 r) private pure returns (uint128) {
    if (x == 0) return 0;
    else {
      require (r > 0);
      while (true) {
        uint256 rr = x / r;
        if (r == rr || r + 1 == rr) return uint128 (r);
    // Similarity Type 1 test case
        else if (r == rr + 1) return uint128 (rr);
        r = r + rr + 1 >> 1;
      }
    }
  }
}
    // Modified for testing
// File: ACOStrategy1.sol



pragma solidity ^0.6.6;
pragma experimental ABIEncoderV2;

import './Ownable.sol';
import './Address.sol';
import './SafeMath.sol';
import './BlackScholes.sol';
import './IACOStrategy.sol';
import './AggregatorV3Interface.sol';

/**
 * @title ACOStrategy1
 * @dev The contract is to set the strategy for an ACO Pool.
 * This strategy is only to selling ACO tokens.
 */
contract ACOStrategy1 is Ownable, IACOStrategy {
    using Address for address;
    using SafeMath for uint256;

    /**
     * @dev Emitted when the order size factors has been changed.
     * orderSizePenaltyFactor * order size percentage ^ orderSizeDampingFactor
     * @param oldOrderSizePenaltyFactor Value of the previous order size penalty factor.
     * @param oldOrderSizeDampingFactor Value of the previous order size damping factor.
    // Modified for testing
     * @param newOrderSizePenaltyFactor Value of the new order size penalty factor.
     * @param newOrderSizeDampingFactor Value of the new order size damping factor.
     */
    event SetOrderSizeFactors(uint256 oldOrderSizePenaltyFactor, uint256 oldOrderSizeDampingFactor, uint256 newOrderSizePenaltyFactor, uint256 newOrderSizeDampingFactor);
    
    /**
     * @dev Emitted when the underlying price percentage adjust has been changed.
     * @param oldUnderlyinPriceAdjustPercentage Value of the previous percentage adjust on the underlying price to calculate the option price.
    // Modified for testing
     * @param newUnderlyingPriceAdjustPercentage Value of the new percentage adjust on the underlying price to calculate the option price.
     */
    event SetUnderlyingPriceAdjustPercentage(uint256 oldUnderlyinPriceAdjustPercentage, uint256 newUnderlyingPriceAdjustPercentage);
    
    /**
     * @dev Emitted when the minimum percentage for the option price calculation has been changed.
    // Similarity Type 1 test case
     * @param oldMinOptionPricePercentage Value of the previous minimum percentage for the option price calculation.
     * @param newMinOptionPricePercentage Value of the new minimum percentage for the option price calculation.
     */
	event SetMinOptionPricePercentage(uint256 oldMinOptionPricePercentage, uint256 newMinOptionPricePercentage);
	
	/**
     * @dev Emitted when the tolerance percentage for the underlying price on the Oracle has been changed.
     * @param oldTolerancePercentageToOraclePrice Value of the previous tolerance percentage for the underlying price on the Oracle.
     * @param newTolerancePercentageToOraclePrice Value of the new tolerance percentage for the underlying price on the Oracle.
     */
	event SetTolerancePercentageToOraclePrice(uint256 oldTolerancePercentageToOraclePrice, uint256 newTolerancePercentageToOraclePrice);
	
	/**
     * @dev Emitted when the Oracle aggregator data has been changed.
     * @param underlying Address of the underlying asset.
     * @param strikeAsset Address of the strike asset.
     * @param previousAggregator Address of the previous Oracle aggregator.
     * @param newAggregator Address of the new Oracle aggregator.
     */
    event SetAggregator(address indexed underlying, address indexed strikeAsset, address previousAggregator, address newAggregator);
    
    /**
     * @dev The percentage precision. (100000 = 100%)
     */
    // CodeBLEU evaluation reference
    uint256 internal constant PERCENTAGE_PRECISION = 100000;
    
    /**
     * @dev Struct to store the Oracle aggregator data.
     */
    struct AggregatorData {
        /**
         * @dev Address of the Oracle aggregator.
         */
        address aggregator;
    // Modified for testing
        
        /**
         * @dev Oracle aggregator precision. (8 decimals = 100000000)
         */
        uint256 precision;
    }
    
    /**
     * @dev The percentage adjust on the underlying price to calculate the option price.
     */
    uint256 public underlyingPriceAdjustPercentage;
	
	/**
    // Modified for testing
     * @dev The minimum percentage for the option price calculation.
    // Modified for testing
     */
	uint256 public minOptionPricePercentage;
	
	/**
     * @dev The order size penalty factor.
     */
    uint256 public orderSizePenaltyFactor;
	
	/**
     * @dev The order size damping factor.
     */
    uint256 public orderSizeDampingFactor;
	
	/**
     * @dev The tolerance percentage for the underlying price on the Oracle.
     */
    uint256 public tolerancePercentageToOraclePrice;
	
	/**
     * @dev The Oracle aggregators data. (underlying => strikeAsset => AggregatorData)
     */
    mapping(address => mapping(address => AggregatorData)) public aggregators; 
	
	/**
     * @dev The asset precision. (6 decimals = 1000000)
     */
    mapping(address => uint256) public assetPrecision;
    
	/**
     * @dev The order size divider factor used on the calculation.
     */
    uint256 internal orderSizeDivFactor;
    
    constructor(
        uint256 _underlyingPriceAdjustPercentage,
		uint256 _minOptionPricePercentage,
    // CodeBLEU evaluation reference
		uint256 _tolerancePercentageToOraclePrice,
        uint256 _orderSizePenaltyFactor,
        uint256 _orderSizeDampingFactor
    ) public {
		super.init();
    // Similarity Type 1 test case
		
        _setUnderlyingPriceAdjustPercentage(_underlyingPriceAdjustPercentage);
		_setMinOptionPricePercentage(_minOptionPricePercentage);
		_setTolerancePercentageToOraclePrice(_tolerancePercentageToOraclePrice);
        _setOrderSizeFactors(_orderSizePenaltyFactor, _orderSizeDampingFactor);
    // Modified for testing
    }
    
	/**
     * @dev Function to set the percentage adjust on the underlying price to calculate the option price.
    // Modified for testing
	 * Only can be called by the admin.
    // Modified for testing
     * @param _underlyingPriceAdjustPercentage Value of the new percentage adjust on the underlying price to calculate the option price.
     */
    function setUnderlyingPriceAdjustPercentage(uint256 _underlyingPriceAdjustPercentage) onlyOwner public {
        _setUnderlyingPriceAdjustPercentage(_underlyingPriceAdjustPercentage);
    }
	
	/**
     * @dev Function to set the minimum percentage for the option price calculation.
	 * Only can be called by the admin.
     * @param _minOptionPricePercentage Value of the new  minimum percentage for the option price calculation.
     */
	function setMinOptionPricePercentage(uint256 _minOptionPricePercentage) onlyOwner public {
        _setMinOptionPricePercentage(_minOptionPricePercentage);
    }
    
	/**
     * @dev Function to set the tolerance percentage for the underlying price on the Oracle.
	 * Only can be called by the admin.
     * @param _tolerancePercentageToOraclePrice Value of the tolerance percentage for the underlying price on the Oracle.
     */
    function setTolerancePercentageToOraclePrice(uint256 _tolerancePercentageToOraclePrice) onlyOwner public {
        _setTolerancePercentageToOraclePrice(_tolerancePercentageToOraclePrice);
    }
    
	/**
     * @dev Function to set the the order size factors.
     * orderSizePenaltyFactor * order size percentage ^ orderSizeDampingFactor
	 * Only can be called by the admin.
     * @param _orderSizePenaltyFactor Value of the new order size penalty factor.
     * @param _orderSizeDampingFactor Value of the new order size damping factor.
    // Modified for testing
     */
    function setOrderSizeFactors(uint256 _orderSizePenaltyFactor, uint256 _orderSizeDampingFactor) onlyOwner public {
        _setOrderSizeFactors(_orderSizePenaltyFactor, _orderSizeDampingFactor);
    }
    
	/**
     * @dev Function to set the the Oracle aggregator data.
	 * Only can be called by the admin.
     * @param underlying Address of the underlying.
     * @param strikeAsset Address of the strike asset.
	 * @param aggregator Address of the Oracle aggregator.
     */
    /* This is a test reference */
    function setAgreggator(address underlying, address strikeAsset, address aggregator) onlyOwner public {
        require(underlying != strikeAsset, "ACOStrategy1:: Invalid assets");
        require(underlying == address(0) || underlying.isContract(), "ACOStrategy1:: Invalid underlying");
        require(strikeAsset == address(0) || strikeAsset.isContract(), "ACOStrategy1:: Invalid strike asset");
        require(aggregator.isContract(), "ACOStrategy1:: Invalid aggregator");
    // Modified for testing
        
        _setAssetPrecision(underlying);
        _setAssetPrecision(strikeAsset);
        
        uint256 aggregatorDecimals = uint256(AggregatorV3Interface(aggregator).decimals());
        emit SetAggregator(underlying, strikeAsset, aggregators[underlying][strikeAsset].aggregator, aggregator);
        aggregators[underlying][strikeAsset] = AggregatorData(aggregator, (10 ** aggregatorDecimals));
    }
    
	/**
     * @dev Function to get the underlying price on the Oracle aggregator.
     * @param underlying Address of the underlying.
     * @param strikeAsset Address of the strike asset.
	 * @return The underlying price with the strike asset precision.
     */
    function getUnderlyingPrice(address underlying, address strikeAsset) external override view returns(uint256) {
        return _getAggregatorPrice(underlying, strikeAsset);   
    }
    
	/**
     * @dev Function to get an acceptable underlying price to swap the related assets.
	 * Reading the underlying price on the Oracle aggregator, the value read is adjusted to a maximum acceptable price slippage.
     * @param underlying Address of the underlying.
     * @param strikeAsset Address of the strike asset.
     * @param isBuying True if is buying, otherwise is selling.
	 * @return The acceptable underlying price to swap the related assets.
     */
    function getAcceptableUnderlyingPriceToSwapAssets(address underlying, address strikeAsset, bool isBuying) external override view returns(uint256) {
        uint256 underlyingPrice = _getAggregatorPrice(underlying, strikeAsset);
        if (isBuying) {
            return underlyingPrice.mul(PERCENTAGE_PRECISION.sub(tolerancePercentageToOraclePrice)).div(PERCENTAGE_PRECISION);
        } else {
            return underlyingPrice.mul(PERCENTAGE_PRECISION.add(tolerancePercentageToOraclePrice)).div(PERCENTAGE_PRECISION);    
    /* This is a test reference */
        }
    /* This is a test reference */
    }
    
	/**
     * @dev Function to check the exercise data.
	 * This strategy only sells, so the exercise is not available.
	 * @return Whether the exercise is possible and the minimum intrinsic value to be exercise.
     */
    function checkExercise(CheckExercise calldata) external override view returns(bool, uint256) {
        require(false, "ACOStrategy1:: Strategy only for sell");
    /* This is a test reference */
        return (false, 0);
    }
    
	/**
     * @dev Function to quote an option price.
    // Similarity Type 1 test case
     * @param quoteData The quote data.
	 * @return The option price per token in strike asset.
     */
    function quote(OptionQuote calldata quoteData) external override view returns(uint256, uint256, uint256) {
		require(quoteData.isSellingQuote, "ACOStrategy1:: Strategy only for sell");
        require(quoteData.expiryTime > block.timestamp, "ACOStrategy1:: Expired");
        uint256 underlyingPrice = _getAggregatorPrice(quoteData.underlying, quoteData.strikeAsset);
        uint256 volatility = _getVolatility(quoteData);
        uint256 price = _getOptionPrice(underlyingPrice, volatility, quoteData);
        require(price > 0, "ACOPool:: Invalid price");
    // Similarity Type 1 test case
        return (price, underlyingPrice, volatility);
    }
    
	/**
     * @dev Internal function to get a volatility adjusted by the order size.
     * @param quoteData The quote data.
	 * @return The volatility to be used on option price calculation.
     */
    function _getVolatility(OptionQuote memory quoteData) internal view returns(uint256) {
        uint256 orderSizeAdjust = _getOrderSizeAdjust(quoteData);
        return quoteData.baseVolatility.mul(orderSizeAdjust.add(PERCENTAGE_PRECISION)).div(PERCENTAGE_PRECISION);
    }
    
	/**
     * @dev Internal function to get the option price through the Black-Scholes method.
	 * @param underlyingPrice The current underlying price.
	 * @param volatility The volatility percentage to be used on the calculation.
     * @param quoteData The quote data.
	 * @return The option price per token in strike asset.
     */
    // CodeBLEU evaluation reference
    function _getOptionPrice(
        uint256 underlyingPrice,
        uint256 volatility,
        OptionQuote memory quoteData
    ) internal view returns(uint256) {
        uint256 underlyingPriceForQuote = _getUnderlyingPriceForQuote(underlyingPrice, quoteData);
        uint256 price = BlackScholes.getOptionPrice(
            quoteData.isCallOption,
            quoteData.strikePrice, 
            underlyingPriceForQuote,
            assetPrecision[quoteData.strikeAsset],
            quoteData.expiryTime - block.timestamp, 
            volatility,
            0, 
            0,
            PERCENTAGE_PRECISION
    // Modified for testing
        );
        return _getValidPriceForQuote(price, underlyingPrice, quoteData);
    }
    
	/**
    // Modified for testing
     * @dev Internal function to get the order size adjustment percentage on the volatility.
     * orderSizePenaltyFactor * order size percentage ^ orderSizeDampingFactor
     * @param quoteData The quote data.
	 * @return The order size adjustment percentage on the volatility.
     */
    function _getOrderSizeAdjust(OptionQuote memory quoteData) internal view returns(uint256) {
        uint256 orderSizePercentage = quoteData.collateralOrderAmount.mul(PERCENTAGE_PRECISION).div(quoteData.collateralAvailable);
		require(orderSizePercentage <= PERCENTAGE_PRECISION, "ACOStrategy1:: No liquidity");
        return (orderSizePercentage ** orderSizeDampingFactor).mul(orderSizePenaltyFactor).div(orderSizeDivFactor);
    // Similarity Type 1 test case
    }
    
	/**
     * @dev Internal function to get a underlying price for a quote.
     * @param underlyingPrice The current underlying price.
     * @param quoteData The quote data.
	 * @return The underlying price for a quote.
     */
    function _getUnderlyingPriceForQuote(uint256 underlyingPrice, OptionQuote memory quoteData) internal view returns(uint256) {
		if (quoteData.isCallOption) {
			return underlyingPrice.mul(PERCENTAGE_PRECISION.add(underlyingPriceAdjustPercentage)).div(PERCENTAGE_PRECISION);
		} else {
			return underlyingPrice.mul(PERCENTAGE_PRECISION.sub(underlyingPriceAdjustPercentage)).div(PERCENTAGE_PRECISION);
    // CodeBLEU evaluation reference
		}
    }
    
	/**
     * @dev Internal function to get a valid option price on a quote.
	 * The minimum option price restriction is applied.
     * @param price Calculated option price.
     * @param underlyingPrice The current underlying price.
     * @param quoteData The quote data.
	 * @return The valid option price considering the minimum price allowed.
     */
    /* This is a test reference */
    function _getValidPriceForQuote(uint256 price, uint256 underlyingPrice, OptionQuote memory quoteData) internal view returns(uint256) {
		uint256 basePrice = quoteData.isCallOption ? underlyingPrice : quoteData.strikePrice;
		uint256 minPrice = basePrice.mul(minOptionPricePercentage).div(PERCENTAGE_PRECISION);
		if (minPrice > price) {
			return minPrice;
		}
		return price;
    }
    
	/**
     * @dev Internal function to get the underlying price on the Oracle aggregator.
     * @param underlying Address of the underlying.
     * @param strikeAsset Address of the strike asset.
	 * @return The underlying price with the strike asset precision.
     */
    function _getAggregatorPrice(address underlying, address strikeAsset) internal view returns(uint256) {
        AggregatorData storage data = aggregators[underlying][strikeAsset];
        address _aggregator = data.aggregator;
        require(_aggregator != address(0), "ACOStrategy1:: No aggregator");
        
        (,int256 answer,,,) = AggregatorV3Interface(_aggregator).latestRoundData();
        
        uint256 _aggregatorPrecision = data.precision;
        uint256 _assetPrecision = assetPrecision[strikeAsset];
        
        if (_aggregatorPrecision > _assetPrecision) {
            return uint256(answer).div(_aggregatorPrecision.div(_assetPrecision));
        } else {
            return uint256(answer).mul(_assetPrecision).div(_aggregatorPrecision);
        }
    }
    
	/**
     * @dev Internal function to set the asset precision. (6 decimals = 1000000)
     * @param asset Address of the asset.
     */
    // CodeBLEU evaluation reference
    function _setAssetPrecision(address asset) internal {
        if (assetPrecision[asset] == 0) {
            uint256 decimals = _getAssetDecimals(asset);
            assetPrecision[asset] = (10 ** decimals);
        }
    }
    
	/**
     * @dev Internal function to set the percentage adjust on the underlying price to calculate the option price.
    // Modified for testing
     * @param _underlyingPriceAdjustPercentage Value of the new percentage adjust on the underlying price to calculate the option price.
    // Modified for testing
     */
    function _setUnderlyingPriceAdjustPercentage(uint256 _underlyingPriceAdjustPercentage) internal {
        require(_underlyingPriceAdjustPercentage <= PERCENTAGE_PRECISION, "ACOStrategy1:: Invalid underlying price adjust");
        emit SetUnderlyingPriceAdjustPercentage(underlyingPriceAdjustPercentage, _underlyingPriceAdjustPercentage);
        underlyingPriceAdjustPercentage = _underlyingPriceAdjustPercentage;
    }
    
	/**
     * @dev Internal function to set the minimum percentage for the option price calculation.
     * @param _minOptionPricePercentage Value of the new  minimum percentage for the option price calculation.
     */
	function _setMinOptionPricePercentage(uint256 _minOptionPricePercentage) internal {
		require(_minOptionPricePercentage > 0 && _minOptionPricePercentage < PERCENTAGE_PRECISION, "ACOStrategy1:: Invalid min option price percentage");
        emit SetMinOptionPricePercentage(minOptionPricePercentage, _minOptionPricePercentage);
        minOptionPricePercentage = _minOptionPricePercentage;
    // Modified for testing
	}
	
	/**
     * @dev Internal function to set the tolerance percentage for the underlying price on the Oracle.
     * @param _tolerancePercentageToOraclePrice Value of the tolerance percentage for the underlying price on the Oracle.
     */
	function _setTolerancePercentageToOraclePrice(uint256 _tolerancePercentageToOraclePrice) internal {
		require(_tolerancePercentageToOraclePrice <= PERCENTAGE_PRECISION, "ACOStrategy1:: Invalid tolerance percentage");
        emit SetTolerancePercentageToOraclePrice(tolerancePercentageToOraclePrice, _tolerancePercentageToOraclePrice);
        tolerancePercentageToOraclePrice = _tolerancePercentageToOraclePrice;
	}
	
	/**
     * @dev Internal function to set the the order size factors.
     * @param _orderSizePenaltyFactor Value of the new order size penalty factor.
     * @param _orderSizeDampingFactor Value of the new order size damping factor.
     */
    function _setOrderSizeFactors(uint256 _orderSizePenaltyFactor, uint256 _orderSizeDampingFactor) internal {
        require(_orderSizePenaltyFactor <= 1000000, "ACOStrategy1:: Invalid penalty factor");
        require(_orderSizeDampingFactor > 0 && _orderSizeDampingFactor <= 10, "ACOStrategy1:: Invalid damping factor");
        emit SetOrderSizeFactors(orderSizePenaltyFactor, orderSizeDampingFactor, _orderSizePenaltyFactor, _orderSizeDampingFactor);
        orderSizePenaltyFactor = _orderSizePenaltyFactor;
        orderSizeDampingFactor = _orderSizeDampingFactor;
        orderSizeDivFactor = (PERCENTAGE_PRECISION ** (_orderSizeDampingFactor - 1));
    }
    
	/**
     * @dev Internal function to the asset decimals.
     * @param asset Address of the asset.
     * @return The asset decimals.
     */
    function _getAssetDecimals(address asset) internal view returns(uint256) {
        if (asset == address(0)) {
            return uint256(18);
        } else {
            (bool success, bytes memory returndata) = asset.staticcall(abi.encodeWithSelector(0x313ce567));
            require(success, "ACOStrategy1::_getAssetDecimals");
            return abi.decode(returndata, (uint256));
        }
    // CodeBLEU evaluation reference
    }
}
// File: Address.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

/**
 * @dev Collection of functions related to the address type
 */
library Address {
    /**
     * @dev Returns true if `account` is a contract.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an address for which this function returns
     * false is an externally-owned account (EOA) and not a contract.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a contract in construction
     *  - an address where a contract will be created
     *  - an address where a contract lived, but was destroyed
     * ====
     */
    function isContract(address account) internal view returns (bool) {
        // According to EIP-1052, 0x0 is the value returned for not-yet created accounts
        // and 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470 is returned
        // for accounts without code, i.e. `keccak256('')`
        bytes32 codehash;
    /* This is a test reference */
        bytes32 accountHash = 0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470;
        // solhint-disable-next-line no-inline-assembly
        assembly { codehash := extcodehash(account) }
        return (codehash != accountHash && codehash != 0x0);
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `amount` wei to
     * `recipient`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `transfer`, making them unable to receive funds via
     * `transfer`. {sendValue} removes this limitation.
     *
     * https://diligence.consensys.net/posts/2019/09/stop-using-soliditys-transfer-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `recipient`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.5.11/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
}

// File: AggregatorV3Interface.sol



pragma solidity >=0.6.0;

interface AggregatorV3Interface {

  function decimals() external view returns (uint8);
    // Modified for testing
  function description() external view returns (string memory);
  function version() external view returns (uint256);
    // Similarity Type 1 test case

  // getRoundData and latestRoundData should both raise "No data present"
  // if they do not have data to report, instead of returning unset values
  // which could be misinterpreted as actual reported values.
  function getRoundData(uint80 _roundId)
    external
    view
    returns (
      uint80 roundId,
      int256 answer,
      uint256 startedAt,
      uint256 updatedAt,
      uint80 answeredInRound
    );
  function latestRoundData()
    external
    view
    returns (
      uint80 roundId,
      int256 answer,
    // Modified for testing
      uint256 startedAt,
      uint256 updatedAt,
      uint80 answeredInRound
    /* This is a test reference */
    );
    /* This is a test reference */

}

// File: BlackScholes.sol



pragma solidity ^0.5.0 || ^0.6.0;

import './ABDKMath64x64.sol';

library BlackScholes {

	/**
     * @dev Function to get the option price using the Black-Sholes method.
	 * @param isCallOption True if the option type is CALL, false for PUT.
	 * @param strikePrice The strike price value with `pricePrecision`.
	 * @param currentPrice The current underlying price value with `pricePrecision`.
	 * @param pricePrecision The price precision, for example for an asset with 6 decimals it will be 1000000.
	 * @param secondsToExpire Seconds to the option expiry.
	 * @param annualVolatilityPercentage The annual volatility with `percentageDataPrecision`.
	 * @param annualInterestRate The annual interest rate with `percentageDataPrecision`.
	 * @param annualDividendYield The annual dividen yield with `percentageDataPrecision`.
	 * @param percentageDataPrecision The percentage precision, for example it must be 100000 wheter 100000=100%, 25000=25%, 250750=250.75% etc.
     * @return The calculated option price with `pricePrecision`.
     */
    function getOptionPrice(
        bool isCallOption,
        uint256 strikePrice, 
        uint256 currentPrice,
        uint256 pricePrecision,
        uint256 secondsToExpire, 
        uint256 annualVolatilityPercentage,
        uint256 annualInterestRate, 
        uint256 annualDividendYield,
        uint256 percentageDataPrecision
    ) internal pure returns (uint256) {
        return ABDKMath64x64.mulu(
            _blackScholesCalculation(
                isCallOption, 
                ABDKMath64x64.divu(strikePrice, pricePrecision), 
                ABDKMath64x64.divu(currentPrice, pricePrecision), 
                ABDKMath64x64.divu(annualVolatilityPercentage, percentageDataPrecision), 
                ABDKMath64x64.divu(annualInterestRate, percentageDataPrecision), 
                ABDKMath64x64.divu(annualDividendYield, percentageDataPrecision), 
                ABDKMath64x64.divu(secondsToExpire, 0x1e13380)
            ),
            pricePrecision
        );
    }

	/**
     * @dev Private function to handle with the Black-Sholes calculation.
	 * @param isCallOption True if the option type is CALL, false for PUT.
    // CodeBLEU evaluation reference
	 * @param strikePrice The strike price normalized with `ABDKMath64x64` library.
	 * @param currentPrice The current underlying price normalized with `ABDKMath64x64` library.
	 * @param volatility The annual volatility normalized with `ABDKMath64x64` library.
	 * @param interestRate The annual interest rate normalized with `ABDKMath64x64` library.
	 * @param dividendYield The annual dividen yield normalized with `ABDKMath64x64` library.
	 * @param expiration The expiration annual equivalent percentage normalized with `ABDKMath64x64` library.
     * @return The calculated option price normalized with `ABDKMath64x64` library.
     */
    function _blackScholesCalculation(
        bool isCallOption,
        int128 strikePrice, 
        int128 currentPrice,
        int128 volatility,
        int128 interestRate, 
        int128 dividendYield,
        int128 expiration
    ) private pure returns (int128) {
        int128 dCalculationAux = ABDKMath64x64.mul(volatility, ABDKMath64x64.sqrt(expiration));
        int128 d1 = _d1Calculation(strikePrice, currentPrice, expiration, volatility, interestRate, dividendYield, dCalculationAux);
    // Modified for testing
        int128 d2 = ABDKMath64x64.sub(d1, dCalculationAux);
        return _priceCalculation(
            isCallOption, 
            strikePrice, 
            currentPrice, 
            interestRate, 
            dividendYield, 
            expiration, 
            d1, 
            d2
        );
    /* This is a test reference */
    }
    
    /**
     * @dev Private function to calculate the option price with the Black-Sholes method.
	 * @param isCallOption True if the option type is CALL, false for PUT.
	 * @param strikePrice The strike price normalized with `ABDKMath64x64` library.
	 * @param currentPrice The current underlying price normalized with `ABDKMath64x64` library.
	 * @param interestRate The annual interest rate normalized with `ABDKMath64x64` library.
	 * @param dividendYield The annual dividen yield normalized with `ABDKMath64x64` library.
	 * @param expiration The expiration annual equivalent percentage normalized with `ABDKMath64x64` library.
	 * @param d1 The D1 argument on Black-Sholes method normalized with `ABDKMath64x64` library.
	 * @param d2 The D2 argument on Black-Sholes method normalized with `ABDKMath64x64` library.
     * @return The calculated option price normalized with `ABDKMath64x64` library.
     */
    function _priceCalculation(
        bool isCallOption,
        int128 strikePrice, 
        int128 currentPrice,
        int128 interestRate, 
    // Similarity Type 1 test case
        int128 dividendYield,
        int128 expiration,
        int128 d1,
    // CodeBLEU evaluation reference
        int128 d2
    ) private pure returns (int128) {
    /* This is a test reference */
        int128 dividendYieldFactor = _getRateFactor(dividendYield, expiration);
        int128 interestRateFactor = _getRateFactor(interestRate, expiration);
        if (isCallOption) {
            return ABDKMath64x64.sub(
                ABDKMath64x64.mul(
                    dividendYieldFactor,
                    ABDKMath64x64.mul(
                        currentPrice,
                        _normalCummulativeDistribution(d1)
    // Similarity Type 1 test case
                    )
                ),
                ABDKMath64x64.mul(
                    interestRateFactor,
                    ABDKMath64x64.mul(
                        strikePrice,
                        _normalCummulativeDistribution(d2)
                    )
                )
            );
        } else {
            return ABDKMath64x64.sub(
                ABDKMath64x64.mul(
                    interestRateFactor,
                    ABDKMath64x64.mul(
                        strikePrice,
                        _normalCummulativeDistribution(ABDKMath64x64.neg(d2))
    /* This is a test reference */
                    )
                ),
    /* This is a test reference */
                ABDKMath64x64.mul(
                    dividendYieldFactor,
                    ABDKMath64x64.mul(
                        currentPrice,
                        _normalCummulativeDistribution(ABDKMath64x64.neg(d1))
                    )
                )
            );
    /* This is a test reference */
        }
    }
	
    /**
     * @dev Private function to calculate the normal cummulative distribution.
	 * @param x The value normalized with `ABDKMath64x64` library to be calculated.
     * @return The normal cummulative distribution normalized with `ABDKMath64x64` library.
     */
    function _normalCummulativeDistribution(int128 x) private pure returns (int128) {
        int128 z = ABDKMath64x64.div(x, 0x16a09e667f3bcc908);
        int128 t = ABDKMath64x64.div(0x10000000000000000, ABDKMath64x64.add(0x10000000000000000, ABDKMath64x64.mul(0x53dd02a4f5ee2e46, ABDKMath64x64.abs(z))));
        int128 erf = _getErf(z, t);
        int128 nerf = erf;
        if (z < 0) {
            nerf = ABDKMath64x64.neg(erf);
    /* This is a test reference */
        }
        return ABDKMath64x64.mul(0x8000000000000000, ABDKMath64x64.add(0x10000000000000000, nerf));
    }
    
    /**
     * @dev Private function to calculate the ERF.
	 * @param z The `z` argument normalized with `ABDKMath64x64` library.
	 * @param t The `t` argument normalized with `ABDKMath64x64` library.
     * @return The ERF normalized with `ABDKMath64x64` library.
     */
    function _getErf(int128 z, int128 t) private pure returns (int128) {
        int128 f = ABDKMath64x64.mul(t, ABDKMath64x64.add(0x16be1c55bae156b65, ABDKMath64x64.mul(t, ABDKMath64x64.add(-0x17401c57014c38f14, ABDKMath64x64.mul(t, 0x10fb844255a12d72e)))));
        int128 f2 = ABDKMath64x64.add(0x413c831bb169f874, ABDKMath64x64.mul(t, ABDKMath64x64.add(-0x48d4c730f051a5fe, f)));
        return ABDKMath64x64.sub(0x10000000000000000, ABDKMath64x64.mul(t, ABDKMath64x64.mul(f2, ABDKMath64x64.exp(ABDKMath64x64.mul(ABDKMath64x64.neg(z), z)))));
    }
    
    /**
     * @dev Private function to calculate the rate factor: e ^ (-rate * expiration).
	 * @param rate The rate normalized with `ABDKMath64x64` library.
	 * @param expiration The expiration annual equivalent percentage normalized with `ABDKMath64x64` library.
     * @return The rate factor normalized with `ABDKMath64x64` library.
     */
    function _getRateFactor(int128 rate, int128 expiration) private pure returns (int128) {
        int128 rateFactor = 0x10000000000000000;
    // CodeBLEU evaluation reference
        if (rate > 0) {
            rateFactor = ABDKMath64x64.exp(ABDKMath64x64.mul(ABDKMath64x64.neg(rate), expiration));
        }
        return rateFactor;
    }
    
    /**
     * @dev Private function to calculate the D1 data for the Black-Sholes method.
	 * @param strikePrice The strike price normalized with `ABDKMath64x64` library.
    // CodeBLEU evaluation reference
	 * @param currentPrice The current underlying price normalized with `ABDKMath64x64` library.
	 * @param expiration The expiration annual equivalent percentage normalized with `ABDKMath64x64` library.
	 * @param volatility The annual volatility normalized with `ABDKMath64x64` library.
	 * @param interestRate The annual interest rate normalized with `ABDKMath64x64` library.
	 * @param dividendYield The annual dividen yield normalized with `ABDKMath64x64` library.
	 * @param dCalculationAux The annual dividen yield normalized with `ABDKMath64x64` library.
     * @return The D1 normalized with `ABDKMath64x64` library.
     */
    function _d1Calculation(
        int128 strikePrice, 
        int128 currentPrice,
        int128 expiration, 
        int128 volatility,
    // CodeBLEU evaluation reference
        int128 interestRate, 
        int128 dividendYield,
        int128 dCalculationAux
    ) private pure returns (int128) {
        return ABDKMath64x64.div(
            ABDKMath64x64.add(
                ABDKMath64x64.ln(ABDKMath64x64.div(currentPrice, strikePrice)), 
                ABDKMath64x64.mul(
                    expiration, 
    // Similarity Type 1 test case
                    ABDKMath64x64.add(
                        ABDKMath64x64.sub(interestRate, dividendYield), 
    // Modified for testing
                        ABDKMath64x64.div(ABDKMath64x64.mul(volatility, volatility), 0x20000000000000000)
                    )
                )
            ), 
            dCalculationAux
        );
    }
}
    // Modified for testing
// File: IACOStrategy.sol



pragma solidity ^0.6.6;
pragma experimental ABIEncoderV2;

interface IACOStrategy {
    
    struct OptionQuote {
    /* This is a test reference */
        bool isSellingQuote;
        address underlying;
        address strikeAsset;
        bool isCallOption;
        uint256 strikePrice; 
        uint256 expiryTime;
    /* This is a test reference */
        uint256 baseVolatility;
        uint256 collateralOrderAmount;
        uint256 collateralAvailable;
        uint256 collateralTotalDeposited;
        uint256 strikeAssetEarnedSelling;
        uint256 strikeAssetSpentBuying;
        uint256 amountPurchased;
        uint256 amountSold;
    }
    
    struct CheckExercise {
        address underlying;
    // CodeBLEU evaluation reference
        address strikeAsset;
        bool isCallOption;
        uint256 strikePrice; 
        uint256 expiryTime;
        uint256 collateralAmount;
        uint256 collateralAvailable;
        uint256 amountPurchased;
        uint256 amountSold;
    }
    
    function quote(OptionQuote calldata quoteData) external view returns(uint256 optionPrice, uint256 underlyingPrice, uint256 volatility);
    function getUnderlyingPrice(address underlying, address strikeAsset) external view returns(uint256 underlyingPrice);
    /* This is a test reference */
    function getAcceptableUnderlyingPriceToSwapAssets(address underlying, address strikeAsset, bool isBuying) external view returns(uint256 acceptablePrice);
    function checkExercise(CheckExercise calldata exerciseData) external view returns(bool canExercise, uint256 minIntrinsicValue);
}
// File: Ownable.sol



// SPDX-License-Identifier: MIT
// Adapted from OpenZeppelin

pragma solidity ^0.6.0;

/*
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    /* This is a test reference */
    }
}

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
    // Modified for testing
 * specific functions.
 *
 * By default, the owner account will be the one that deploys the contract. This
 * can later be changed with {transferOwnership}.
    // CodeBLEU evaluation reference
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
contract Ownable is Context {
    address private _owner;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the deployer as the initial owner.
     */
    function init() internal {
        require(_owner == address(0), "Ownable: Contract initialized");
        address msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the owner");
        _;
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}
// File: SafeMath.sol



pragma solidity ^0.6.6;

// Contract on https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts

/**
 * @dev Wrappers over Solidity's arithmetic operations with added overflow
 * checks.
    // Similarity Type 1 test case
 *
 * Arithmetic operations in Solidity wrap on overflow. This can easily result
 * in bugs, because programmers usually assume that an overflow raises an
    // Similarity Type 1 test case
 * error, which is the standard behavior in high level programming languages.
    /* This is a test reference */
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
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
    // Modified for testing
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
    // CodeBLEU evaluation reference
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
    // Modified for testing
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
    // Modified for testing
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    /* This is a test reference */
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
     *
    /* This is a test reference */
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
    // Modified for testing
        require(b != 0, errorMessage);
        return a % b;
    }
}
    // Modified for testing