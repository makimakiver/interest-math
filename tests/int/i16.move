#[test_only]
module interest_math::i16_tests;

use interest_math::i16::{Self, from_u16, negative_from_u16 as negative_from};
use sui::test_utils::assert_eq;

#[test]
fun test_simple_functions() {
    assert_eq(i16::zero().value(), 0);
    assert_eq(i16::max().value(), 32767);
    assert_eq(i16::min().value(), 32768);
    assert_eq(i16::from_u16(1).value(), 1);
    assert_eq(from_u16(32767).value(), 32767);
    assert_eq(negative_from(32768).value(), 32768);
}

#[test]
fun test_compare_functions() {
    assert_eq(i16::eq(i16::zero(), i16::zero()), true);
    assert_eq(i16::eq(i16::zero(), from_u16(1)), false);
    assert_eq(i16::eq(negative_from(2), from_u16(2)), false);

    assert_eq(
        i16::lt(negative_from(2), negative_from(1)),
        true,
    );
    assert_eq(
        i16::lt(negative_from(1), negative_from(2)),
        false,
    );
    assert_eq(i16::lt(from_u16(2), from_u16(1)), false);
    assert_eq(i16::lt(from_u16(1), from_u16(2)), true);
    assert_eq(i16::lt(from_u16(2), from_u16(2)), false);

    assert_eq(
        i16::lte(negative_from(2), negative_from(1)),
        true,
    );
    assert_eq(
        i16::lte(negative_from(1), negative_from(2)),
        false,
    );
    assert_eq(i16::lte(from_u16(2), from_u16(1)), false);
    assert_eq(i16::lte(from_u16(1), from_u16(2)), true);
    assert_eq(i16::lte(from_u16(2), from_u16(2)), true);

    assert_eq(
        i16::gt(negative_from(2), negative_from(1)),
        false,
    );
    assert_eq(
        i16::gt(negative_from(1), negative_from(2)),
        true,
    );
    assert_eq(i16::gt(from_u16(2), from_u16(1)), true);
    assert_eq(i16::gt(from_u16(1), from_u16(2)), false);
    assert_eq(i16::gt(from_u16(2), from_u16(2)), false);

    assert_eq(
        i16::gte(negative_from(2), negative_from(1)),
        false,
    );
    assert_eq(
        i16::gte(negative_from(1), negative_from(2)),
        true,
    );
    assert_eq(i16::gte(from_u16(2), from_u16(1)), true);
    assert_eq(i16::gte(from_u16(2), from_u16(2)), true);
}

#[test]
fun test_truncate_to_u8() {
    assert_eq(i16::truncate_to_u8(from_u16(0)), 0);
    assert_eq(i16::truncate_to_u8(i16::max()), 255);
    assert_eq(i16::truncate_to_u8(negative_from(230)), 26);
    assert_eq(i16::truncate_to_u8(negative_from(128)), 128);
    assert_eq(i16::truncate_to_u8(from_u16(256)), 0);
}

// #[test]
// fun test_truncate_to_u16() {
//     assert_eq(i16::truncate_to_u8(from_u16(0)), 0);
//     assert_eq(i16::truncate_to_u8(from_u16(255)), 255);
//     assert_eq(i16::truncate_to_u8(from_u16(256)), 0);
//     assert_eq(i16::truncate_to_u8(negative_from(32768)), 32768);
//     assert_eq(i16::truncate_to_u8(i16::max()), 255);
//     assert_eq(i16::truncate_to_u8(from_u16(12345)), 12345);
//     assert_eq(i16::truncate_to_u8(negative_from(9876)), 55660);
//     assert_eq(i16::truncate_to_u8(from_u16(32768)), 32768);
//     assert_eq(i16::truncate_to_u8(from_u16(50000)), 50000);
// }

#[test]
fun test_compare() {
    assert_eq(from_u16(123).eq(from_u16(123)), true);
    assert_eq(
        negative_from(123).eq(negative_from(123)),
        true,
    );

    assert_eq(from_u16(123).lt(from_u16(234)), true);
    assert_eq(from_u16(234).gt(from_u16(123)), true);

    assert_eq(
        negative_from(234).lt(negative_from(123)),
        true,
    );
    assert_eq(
        negative_from(123).gt(negative_from(234)),
        true,
    );

    assert_eq(negative_from(123).lt(from_u16(234)), true);
    assert_eq(from_u16(123).gt(negative_from(234)), true);

    assert_eq(negative_from(123).lte(from_u16(1)), true);
    assert_eq(from_u16(234).gte(from_u16(123)), true);

    assert_eq(negative_from(123).lte(from_u16(1)), true);
    assert_eq(from_u16(234).gte(from_u16(123)), true);

    assert_eq(from_u16(123).gte(from_u16(123)), true);
    assert_eq(from_u16(123).lte(from_u16(123)), true);

    assert_eq(
        negative_from(123).gte(negative_from(123)),
        true,
    );
    assert_eq(
        negative_from(123).lte(negative_from(123)),
        true,
    );
}

#[test]
fun test_add() {
    // Basic positive number addition
    assert_eq(from_u16(5).add(from_u16(3)), from_u16(8));

    // Adding Zero
    assert_eq(from_u16(42).add(from_u16(0)), from_u16(42));

    // Negative number (in two's complement)
    assert_eq(
        negative_from(2).add(negative_from(3)),
        negative_from(5),
    );

    // Mixed positive and negative numbers
    assert_eq(
        from_u16(10).add(negative_from(15)),
        negative_from(5),
    );
    assert_eq(negative_from(10).add(from_u16(15)), from_u16(5));

    // Minimum + Max
    assert_eq(i16::min().add(i16::max()), negative_from(1));

    // Any number - 1 should decrement the number
    assert_eq(from_u16(123).add(negative_from(1)), from_u16(122));

    // Zero + Any number should be the same number
    assert_eq(from_u16(123).add(from_u16(0)), from_u16(123));
}

#[test, expected_failure(abort_code = i16::EOverflow, location = i16)]
fun test_add_overflow() {
    i16::max().add(from_u16(1));
}

#[test, expected_failure(abort_code = i16::EOverflow, location = i16)]
fun test_add_underflow() {
    i16::min().add(negative_from(1));
}

#[test]
fun test_sub() {
    // Basic positive subtraction
    assert_eq(from_u16(8).sub(from_u16(3)), from_u16(5));

    // Subtracting zero
    assert_eq(from_u16(8).sub(from_u16(0)), from_u16(8));
    assert_eq(from_u16(0).sub(from_u16(8)), negative_from(8));
    assert_eq(from_u16(0).sub(from_u16(0)), from_u16(0));
    assert_eq(
        negative_from(0).sub(from_u16(0)),
        negative_from(0),
    );

    // Subtracting a negative number
    assert_eq(
        negative_from(5).sub(negative_from(3)),
        negative_from(2),
    );

    // Positive and negative subtraction
    assert_eq(from_u16(5).sub(negative_from(3)), from_u16(8));
    assert_eq(
        negative_from(5).sub(from_u16(3)),
        negative_from(8),
    );

    // Subtracting a larger number
    assert_eq(from_u16(8).sub(from_u16(11)), negative_from(3));

    // Subtracting a negative number from_u16 a positive number
    assert_eq(
        negative_from(5).sub(from_u16(3)),
        negative_from(8),
    );

    // Minimum + Max
    assert_eq(i16::max().sub(i16::max()), from_u16(0));

    assert_eq(
        i16::max().sub(i16::max()).sub(i16::max()),
        i16::min().add(from_u16(1)),
    );
}

#[test, expected_failure(abort_code = i16::EOverflow, location = i16)]
fun test_sub_overflow() {
    i16::max().sub(negative_from(1));
}

#[test, expected_failure(abort_code = i16::EOverflow, location = i16)]
fun test_sub_underflow() {
    i16::min().sub(from_u16(1));
}

#[test]
fun test_mul() {
    // Basic Positive Multiplication
    assert_eq(from_u16(5).mul(from_u16(3)), from_u16(15));

    // Multiplying by Zero
    assert_eq(from_u16(123).mul(from_u16(0)), from_u16(0));
    assert_eq(from_u16(0).mul(from_u16(123)), from_u16(0));

    // Multiplying by One
    assert_eq(from_u16(123).mul(from_u16(1)), from_u16(123));
    assert_eq(from_u16(1).mul(from_u16(123)), from_u16(123));

    // Multiplying by Negative Number
    assert_eq(
        from_u16(123).mul(negative_from(3)),
        negative_from(369),
    );
    assert_eq(
        negative_from(123).mul(from_u16(3)),
        negative_from(369),
    );

    // Multiple Positive By Negative
    assert_eq(
        from_u16(123).mul(negative_from(3)),
        negative_from(369),
    );
    assert_eq(
        negative_from(123).mul(from_u16(3)),
        negative_from(369),
    );

    // Multiple Negative By Positive
    assert_eq(
        negative_from(123).mul(from_u16(3)),
        negative_from(369),
    );
    assert_eq(
        from_u16(123).mul(negative_from(3)),
        negative_from(369),
    );

    // Multiple Negative By Negative
    assert_eq(
        negative_from(123).mul(negative_from(3)),
        from_u16(369),
    );

    // Near Maximum
    assert_eq(
        i16::max().div(from_u16(2)).mul(from_u16(2)),
        i16::max().sub(from_u16(1)),
    );

    // Near Minimum
    assert_eq(
        i16::min().div(from_u16(2)).mul(from_u16(2)),
        i16::min(),
    );
}

#[test]
fun test_div() {
    // Basic Positive Division
    assert_eq(from_u16(15).div(from_u16(3)), from_u16(5));

    // Dividing by one
    assert_eq(from_u16(123).div(from_u16(1)), from_u16(123));

    // Division of zero
    assert_eq(from_u16(0).div(from_u16(123)), from_u16(0));

    // Divide Two Negative Numbers
    assert_eq(
        negative_from(123).div(negative_from(3)),
        from_u16(41),
    );

    // Divide Negative by Positive
    assert_eq(
        negative_from(123).div(from_u16(3)),
        negative_from(41),
    );

    // Divide Positive by Negative
    assert_eq(
        from_u16(123).div(negative_from(3)),
        negative_from(41),
    );

    // Divide Maximum by 2
    assert_eq(i16::max().div(from_u16(2)), from_u16(16383));

    // Divide Minimum by 2
    assert_eq(
        i16::min().div(from_u16(2)),
        negative_from(16384),
    );

    // Round towards zero
    assert_eq(from_u16(123).div(from_u16(10)), from_u16(12));
    assert_eq(
        negative_from(123).div(from_u16(10)),
        negative_from(12),
    );
}

#[test, expected_failure(abort_code = i16::EDivByZero, location = i16)]
fun test_div_by_zero() {
    from_u16(123).div(from_u16(0));
}

#[test]
fun test_ceil_div() {
    // Basic Positive Even Division
    assert_eq(from_u16(10).div_up(from_u16(2)), from_u16(5));

    // Basic Positive Division Round Up
    assert_eq(from_u16(11).div_up(from_u16(2)), from_u16(6));
    // Division of zero
    assert_eq(from_u16(0).div(from_u16(123)), from_u16(0));

    // Divide Two Negative Numbers
    assert_eq(
        negative_from(123).div(negative_from(3)),
        from_u16(41),
    );

    // Divide Negative by Positive
    assert_eq(
        negative_from(123).div(from_u16(3)),
        negative_from(41),
    );

    // Divide Positive by Negative
    assert_eq(
        from_u16(123).div(negative_from(3)),
        negative_from(41),
    );

    // Divide Maximum by 2
    assert_eq(i16::max().div(from_u16(2)), from_u16(16383));

    // Divide Minimum by 2
    assert_eq(
        i16::min().div(from_u16(2)),
        negative_from(16384),
    );
}

#[test, expected_failure(abort_code = i16::EDivByZero, location = i16)]
fun test_ceil_div_by_zero() {
    from_u16(123).div_up(from_u16(0));
}

#[test]
fun test_wrapping_add() {
    // Basic positive number addition
    assert_eq(from_u16(5).wrapping_add(from_u16(3)), from_u16(8));

    // Adding Zero
    assert_eq(from_u16(42).wrapping_add(from_u16(0)), from_u16(42));

    // Negative number (in two's complement)
    assert_eq(
        negative_from(2).wrapping_add(negative_from(3)),
        negative_from(5),
    );

    // Mixed positive and negative numbers
    assert_eq(
        from_u16(10).wrapping_add(negative_from(15)),
        negative_from(5),
    );
    assert_eq(
        negative_from(10).wrapping_add(from_u16(15)),
        from_u16(5),
    );

    // Maximum overflow
    assert_eq(i16::max().wrapping_add(from_u16(1)), i16::min());
    assert_eq(
        i16::max().wrapping_add(from_u16(5)),
        i16::min().wrapping_add(from_u16(4)),
    );

    // Minimum underflow
    assert_eq(
        i16::min().wrapping_add(negative_from(1)),
        i16::max(),
    );
    assert_eq(
        i16::min().wrapping_add(negative_from(5)),
        i16::max().wrapping_add(negative_from(4)),
    );

    // Maximum + Maximum
    assert_eq(
        i16::max().wrapping_add(i16::max()),
        negative_from(2),
    );

    // Minimum + Minimum
    assert_eq(i16::min().wrapping_add(i16::min()), from_u16(0));

    // Any number - 1 should decrement the number
    assert_eq(
        from_u16(123).wrapping_add(negative_from(1)),
        from_u16(122),
    );

    // Zero + Any number should be the same number
    assert_eq(from_u16(123).wrapping_add(from_u16(0)), from_u16(123));
}

#[test]
fun test_wrapping_sub() {
    // Basic positive subtraction
    assert_eq(from_u16(8).wrapping_sub(from_u16(3)), from_u16(5));

    // Subtracting zero
    assert_eq(from_u16(8).wrapping_sub(from_u16(0)), from_u16(8));
    assert_eq(
        from_u16(0).wrapping_sub(from_u16(8)),
        negative_from(8),
    );
    assert_eq(from_u16(0).wrapping_sub(from_u16(0)), from_u16(0));
    assert_eq(
        negative_from(0).wrapping_sub(from_u16(0)),
        negative_from(0),
    );

    // Subtracting a negative number
    assert_eq(
        negative_from(5).wrapping_sub(negative_from(3)),
        negative_from(2),
    );

    // Positive and negative subtraction
    assert_eq(
        from_u16(5).wrapping_sub(negative_from(3)),
        from_u16(8),
    );
    assert_eq(
        negative_from(5).wrapping_sub(from_u16(3)),
        negative_from(8),
    );

    // Subtracting a larger number
    assert_eq(
        from_u16(8).wrapping_sub(from_u16(11)),
        negative_from(3),
    );

    // Subtracting a negative number from_u16 a positive number
    assert_eq(
        negative_from(5).wrapping_sub(from_u16(3)),
        negative_from(8),
    );

    // Minimum + Max
    assert_eq(i16::max().wrapping_sub(i16::max()), from_u16(0));

    assert_eq(
        i16::max().wrapping_sub(i16::max()).wrapping_sub(i16::max()),
        i16::min().add(from_u16(1)),
    );

    assert_eq(
        i16::max().wrapping_sub(negative_from(1)),
        i16::min(),
    );
    assert_eq(i16::min().wrapping_sub(from_u16(1)), i16::max());
}

#[test]
fun test_mod() {
    // Basic Positive Modulo
    assert_eq(from_u16(10).mod(from_u16(3)), from_u16(1));

    // Modulo of zero
    assert_eq(from_u16(0).mod(from_u16(123)), from_u16(0));

    // Modulo of negative number
    assert_eq(
        negative_from(10).mod(from_u16(3)),
        negative_from(1),
    );

    // Modulo of negative number
    assert_eq(from_u16(10).mod(negative_from(3)), from_u16(1));

    // Modulo of negative number
    assert_eq(
        negative_from(10).mod(negative_from(3)),
        negative_from(1),
    );

    // Modulo of maximum
    assert_eq(i16::max().mod(from_u16(1)), from_u16(0));
    assert_eq(i16::max().mod(from_u16(2)), from_u16(1));

    // Modulo of minimum
    assert_eq(i16::min().mod(from_u16(2)), from_u16(0));
    assert_eq(i16::min().mod(from_u16(1)), from_u16(0));
}

#[test, expected_failure(abort_code = i16::EDivByZero, location = i16)]
fun test_mod_by_zero() {
    from_u16(123).mod(from_u16(0));
}

#[test]
fun test_pow() {
    // Basic Positive Power
    assert_eq(from_u16(2).pow(3), from_u16(8));
    assert_eq(from_u16(2).pow(4), from_u16(16));

    // Power of Zero
    assert_eq(from_u16(2).pow(0), from_u16(1));
    assert_eq(negative_from(2).pow(0), from_u16(1));
    assert_eq(from_u16(0).pow(0), from_u16(1));
    assert_eq(from_u16(0).pow(1), from_u16(0));
    assert_eq(from_u16(0).pow(3), from_u16(0));

    // Power of 1
    assert_eq(from_u16(2).pow(1), from_u16(2));
    assert_eq(from_u16(1).pow(100), from_u16(1));

    // Negative Base
    assert_eq(negative_from(2).pow(3), negative_from(8));
    assert_eq(negative_from(2).pow(0), from_u16(1));
    assert_eq(negative_from(2).pow(1), negative_from(2));
    assert_eq(negative_from(2).pow(4), from_u16(16));
    assert_eq(negative_from(2).pow(3), negative_from(8));
}

#[test]
fun test_and() {
    // Basic Positive And
    assert_eq(from_u16(10).and(from_u16(3)), from_u16(2));

    // And with zero
    assert_eq(from_u16(10).and(from_u16(0)), from_u16(0));
    assert_eq(from_u16(0).and(from_u16(10)), from_u16(0));

    // All bits set
    assert_eq(i16::max().and(i16::max()), i16::max());
    assert_eq(i16::max().and(from_u16(5)), from_u16(5));

    // All bits unset
    assert_eq(i16::min().and(i16::min()), i16::min());
    assert_eq(i16::min().and(from_u16(5)), from_u16(0));

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).and(negative_from(2)),
        negative_from(2),
    );

    // Testing Max and Min
    assert_eq(i16::max().and(i16::min()), from_u16(0));

    // Common Bit pattern
    assert_eq(from_u16(0xFF).and(from_u16(0x2F00)), from_u16(0));
}

#[test]
fun test_or() {
    // Basic Positive Case
    assert_eq(from_u16(5).or(from_u16(3)), from_u16(7));

    // Or with zero
    assert_eq(from_u16(5).or(from_u16(0)), from_u16(5));
    assert_eq(from_u16(0).or(from_u16(5)), from_u16(5));
    assert_eq(from_u16(0).or(from_u16(0)), from_u16(0));

    // All bits set
    assert_eq(i16::max().or(i16::max()), i16::max());
    assert_eq(i16::max().or(from_u16(5)), i16::max());

    // All bits unset
    assert_eq(i16::min().or(i16::min()), i16::min());
    assert_eq(
        i16::min().or(from_u16(5)),
        from_u16(5).add(i16::min()),
    );

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).or(negative_from(2)),
        negative_from(1),
    );

    // Testing Max and Min
    assert_eq(i16::max().or(i16::max()), i16::max());
    assert_eq(i16::min().or(i16::min()), i16::min());
    assert_eq(i16::max().or(i16::min()), negative_from(1));

    // Common Bit pattern
    assert_eq(
        from_u16(0xFF).or(from_u16(0x2F00)).value(),
        0x2FFF,
    );
}

#[test]
fun test_xor() {
    // Basic Positive Case
    assert_eq(from_u16(5).xor(from_u16(3)), from_u16(6));

    // Xor with zero
    assert_eq(from_u16(5).xor(from_u16(0)), from_u16(5));
    assert_eq(from_u16(0).xor(from_u16(5)), from_u16(5));
    assert_eq(from_u16(0).xor(from_u16(0)), from_u16(0));

    // All bits set
    assert_eq(i16::max().xor(i16::max()), from_u16(0));
    assert_eq(i16::max().xor(from_u16(5)).value(), 0x7FFA);

    // All bits unset
    assert_eq(i16::min().xor(i16::min()), from_u16(0));
    assert_eq(
        i16::min().xor(from_u16(5)),
        from_u16(5).add(i16::min()),
    );

    // Xor with self
    assert_eq(from_u16(5).xor(from_u16(5)), from_u16(0));

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).xor(negative_from(2)),
        from_u16(1),
    );

    // Testing Max and Min
    assert_eq(i16::max().xor(i16::min()), negative_from(1));

    // Common Bit pattern
    assert_eq(
        from_u16(0xFF).or(from_u16(0x2F00)).value(),
        0x2FFF,
    );
}

#[test]
fun test_not() {
    // Basic Positive Case
    assert_eq(from_u16(5).not(), negative_from(6));

    // Not with zero
    assert_eq(from_u16(0).not(), negative_from(1));

    // All bits set
    assert_eq(i16::max().not(), i16::min());

    // All bits unset
    assert_eq(i16::min().not(), i16::max());

    // All ones (-1)
    assert_eq(negative_from(1).not(), from_u16(0));

    assert_eq(negative_from(2).not(), from_u16(1));

    // Common Bit pattern
    assert_eq(from_u16(0xFF).not().value(), 0xFF00);

    // Common numbers
    assert_eq(from_u16(0x1234).not().value(), 0xEDCB);
}

#[test]
fun test_shr() {
    assert_eq(negative_from(10).shr(1), negative_from(5));
    assert_eq(negative_from(25).shr(3), negative_from(4));
    assert_eq(
        negative_from(32768).shr(1),
        negative_from(16384),
    );
    assert_eq(
        negative_from(12345).shr(15),
        negative_from(1),
    );
    assert_eq(
        negative_from(9876).shr(15),
        negative_from(1),
    );
    assert_eq(negative_from(42).shr(15), negative_from(1));
    assert_eq(negative_from(0).shr(15), negative_from(0));
    assert_eq(from_u16(0).shr(10), from_u16(0));
}

#[test]
fun test_shl() {
    // Basic Positive Case
    assert_eq(from_u16(1).shl(1), from_u16(2));
    assert_eq(from_u16(1).shl(2), from_u16(4));

    // Shift with multiple bit sets
    assert_eq(from_u16(5).shl(1), from_u16(10));
    assert_eq(from_u16(5).shl(2), from_u16(20));

    // Shift Zero
    assert_eq(from_u16(0).shl(1), from_u16(0));
    assert_eq(from_u16(0).shl(15), from_u16(0));

    // Negative number
    assert_eq(negative_from(1).shl(1), negative_from(2));
    assert_eq(negative_from(1).shl(2), negative_from(4));

    // Edge Cases Max and Min
    assert_eq(i16::max().shl(1), negative_from(2));
    assert_eq(i16::min().shl(1), from_u16(0));

    // Maximum valid shift
    assert_eq(from_u16(1).shl(14).value(), 0x4000);
    assert_eq(from_u16(1).shl(15), i16::min());

    // Boundary shifts do not overflow
    assert_eq(from_u16(0xFF).shl(8).value(), 0xFF00);
}

#[test, expected_failure(abort_code = i16::EInvalidBitShift, location = i16)]
fun test_shl_overflow() {
    from_u16(1).shl(32);
}

#[test, expected_failure(abort_code = i16::EInvalidBitShift, location = i16)]
fun test_shr_overflow() {
    from_u16(1).shr(32);
}
