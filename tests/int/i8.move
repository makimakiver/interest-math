#[test_only]
module interest_math::i8_tests;

use interest_math::i8::{Self, from_u8, negative_from_u8 as negative_from};
use sui::test_utils::assert_eq;

#[test]
fun test_simple_functions() {
    assert_eq(i8::zero().value(), 0);
    assert_eq(i8::max().value(), 127);
    assert_eq(i8::min().value(), 128);
    assert_eq(i8::from_u8(1).value(), 1);
    assert_eq(from_u8(127).value(), 127);
    assert_eq(negative_from(128).value(), 128);
}

#[test]
fun test_compare_functions() {
    assert_eq(i8::eq(i8::zero(), i8::zero()), true);
    assert_eq(i8::eq(i8::zero(), from_u8(1)), false);
    assert_eq(i8::eq(negative_from(2), from_u8(2)), false);

    assert_eq(
        i8::lt(negative_from(2), negative_from(1)),
        true,
    );
    assert_eq(
        i8::lt(negative_from(1), negative_from(2)),
        false,
    );
    assert_eq(i8::lt(from_u8(2), from_u8(1)), false);
    assert_eq(i8::lt(from_u8(1), from_u8(2)), true);
    assert_eq(i8::lt(from_u8(2), from_u8(2)), false);

    assert_eq(
        i8::lte(negative_from(2), negative_from(1)),
        true,
    );
    assert_eq(
        i8::lte(negative_from(1), negative_from(2)),
        false,
    );
    assert_eq(i8::lte(from_u8(2), from_u8(1)), false);
    assert_eq(i8::lte(from_u8(1), from_u8(2)), true);
    assert_eq(i8::lte(from_u8(2), from_u8(2)), true);

    assert_eq(
        i8::gt(negative_from(2), negative_from(1)),
        false,
    );
    assert_eq(
        i8::gt(negative_from(1), negative_from(2)),
        true,
    );
    assert_eq(i8::gt(from_u8(2), from_u8(1)), true);
    assert_eq(i8::gt(from_u8(1), from_u8(2)), false);
    assert_eq(i8::gt(from_u8(2), from_u8(2)), false);

    assert_eq(
        i8::gte(negative_from(2), negative_from(1)),
        false,
    );
    assert_eq(
        i8::gte(negative_from(1), negative_from(2)),
        true,
    );
    assert_eq(i8::gte(from_u8(2), from_u8(1)), true);
    assert_eq(i8::gte(from_u8(2), from_u8(2)), true);
}

// #[test]
// fun test_truncate_to_u8() {
//     assert_eq(i8::truncate_to_u8(from_u8(0)), 0);
//     assert_eq(i8::truncate_to_u8(i8::max()), 255);
//     assert_eq(i8::truncate_to_u8(negative_from(230)), 26);
//     assert_eq(i8::truncate_to_u8(negative_from(128)), 128);
//     assert_eq(i8::truncate_to_u8(from_u8(256)), 0);
// }

// #[test]
// fun test_truncate_to_u16() {
//     assert_eq(i8::truncate_to_u8(from_u8(0)), 0);
//     assert_eq(i8::truncate_to_u8(from_u8(255)), 255);
//     assert_eq(i8::truncate_to_u8(from_u8(256)), 0);
//     assert_eq(i8::truncate_to_u8(negative_from(32768)), 32768);
//     assert_eq(i8::truncate_to_u8(i8::max()), 255);
//     assert_eq(i8::truncate_to_u8(from_u8(12345)), 12345);
//     assert_eq(i8::truncate_to_u8(negative_from(9876)), 55660);
//     assert_eq(i8::truncate_to_u8(from_u8(32768)), 32768);
//     assert_eq(i8::truncate_to_u8(from_u8(50000)), 50000);
// }

#[test]
fun test_compare() {
    assert_eq(from_u8(123).eq(from_u8(123)), true);
    assert_eq(
        negative_from(123).eq(negative_from(123)),
        true,
    );

    assert_eq(from_u8(23).lt(from_u8(24)), true);
    assert_eq(from_u8(24).gt(from_u8(23)), true);

    assert_eq(
        negative_from(24).lt(negative_from(23)),
        true,
    );
    assert_eq(
        negative_from(23).gt(negative_from(24)),
        true,
    );

    assert_eq(negative_from(23).lt(from_u8(24)), true);
    assert_eq(from_u8(23).gt(negative_from(24)), true);

    assert_eq(negative_from(23).lte(from_u8(1)), true);
    assert_eq(from_u8(24).gte(from_u8(23)), true);

    assert_eq(negative_from(23).lte(from_u8(1)), true);
    assert_eq(from_u8(24).gte(from_u8(23)), true);

    assert_eq(from_u8(123).gte(from_u8(123)), true);
    assert_eq(from_u8(123).lte(from_u8(123)), true);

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
    assert_eq(from_u8(5).add(from_u8(3)), from_u8(8));

    // Adding Zero
    assert_eq(from_u8(42).add(from_u8(0)), from_u8(42));

    // Negative number (in two's complement)
    assert_eq(
        negative_from(2).add(negative_from(3)),
        negative_from(5),
    );

    // Mixed positive and negative numbers
    assert_eq(
        from_u8(10).add(negative_from(15)),
        negative_from(5),
    );
    assert_eq(negative_from(10).add(from_u8(15)), from_u8(5));

    // Minimum + Max
    assert_eq(i8::min().add(i8::max()), negative_from(1));

    // Any number - 1 should decrement the number
    assert_eq(from_u8(123).add(negative_from(1)), from_u8(122));

    // Zero + Any number should be the same number
    assert_eq(from_u8(123).add(from_u8(0)), from_u8(123));
}

#[test, expected_failure(abort_code = i8::EOverflow, location = i8)]
fun test_add_overflow() {
    i8::max().add(from_u8(1));
}

#[test, expected_failure(abort_code = i8::EOverflow, location = i8)]
fun test_add_underflow() {
    i8::min().add(negative_from(1));
}

#[test]
fun test_sub() {
    // Basic positive subtraction
    assert_eq(from_u8(8).sub(from_u8(3)), from_u8(5));

    // Subtracting zero
    assert_eq(from_u8(8).sub(from_u8(0)), from_u8(8));
    assert_eq(from_u8(0).sub(from_u8(8)), negative_from(8));
    assert_eq(from_u8(0).sub(from_u8(0)), from_u8(0));
    assert_eq(
        negative_from(0).sub(from_u8(0)),
        negative_from(0),
    );

    // Subtracting a negative number
    assert_eq(
        negative_from(5).sub(negative_from(3)),
        negative_from(2),
    );

    // Positive and negative subtraction
    assert_eq(from_u8(5).sub(negative_from(3)), from_u8(8));
    assert_eq(
        negative_from(5).sub(from_u8(3)),
        negative_from(8),
    );

    // Subtracting a larger number
    assert_eq(from_u8(8).sub(from_u8(11)), negative_from(3));

    // Subtracting a negative number from_u8 a positive number
    assert_eq(
        negative_from(5).sub(from_u8(3)),
        negative_from(8),
    );

    // Minimum + Max
    assert_eq(i8::max().sub(i8::max()), from_u8(0));

    assert_eq(
        i8::max().sub(i8::max()).sub(i8::max()),
        i8::min().add(from_u8(1)),
    );
}

#[test, expected_failure(abort_code = i8::EOverflow, location = i8)]
fun test_sub_overflow() {
    i8::max().sub(negative_from(1));
}

#[test, expected_failure(abort_code = i8::EOverflow, location = i8)]
fun test_sub_underflow() {
    i8::min().sub(from_u8(1));
}

#[test]
fun test_mul() {
    // Basic Positive Multiplication
    assert_eq(from_u8(5).mul(from_u8(3)), from_u8(15));

    // Multiplying by Zero
    assert_eq(from_u8(123).mul(from_u8(0)), from_u8(0));
    assert_eq(from_u8(0).mul(from_u8(123)), from_u8(0));

    // Multiplying by One
    assert_eq(from_u8(123).mul(from_u8(1)), from_u8(123));
    assert_eq(from_u8(1).mul(from_u8(123)), from_u8(123));

    // Multiplying by Negative Number
    assert_eq(
        from_u8(12).mul(negative_from(3)),
        negative_from(36),
    );
    assert_eq(
        negative_from(12).mul(from_u8(3)),
        negative_from(36),
    );

    // Multiple Positive By Negative
    assert_eq(
        from_u8(12).mul(negative_from(3)),
        negative_from(36),
    );
    assert_eq(
        negative_from(12).mul(from_u8(3)),
        negative_from(36),
    );

    // Multiple Negative By Positive
    assert_eq(
        negative_from(12).mul(from_u8(3)),
        negative_from(36),
    );
    assert_eq(
        from_u8(12).mul(negative_from(3)),
        negative_from(36),
    );

    // Multiple Negative By Negative
    assert_eq(
        negative_from(12).mul(negative_from(3)),
        from_u8(36),
    );

    // Near Maximum
    assert_eq(
        i8::max().div(from_u8(2)).mul(from_u8(2)),
        i8::max().sub(from_u8(1)),
    );

    // Near Minimum
    assert_eq(
        i8::min().div(from_u8(2)).mul(from_u8(2)),
        i8::min(),
    );
}

#[test]
fun test_div() {
    // Basic Positive Division
    assert_eq(from_u8(15).div(from_u8(3)), from_u8(5));

    // Dividing by one
    assert_eq(from_u8(123).div(from_u8(1)), from_u8(123));

    // Division of zero
    assert_eq(from_u8(0).div(from_u8(123)), from_u8(0));

    // Divide Two Negative Numbers
    assert_eq(
        negative_from(123).div(negative_from(3)),
        from_u8(41),
    );

    // Divide Negative by Positive
    assert_eq(
        negative_from(123).div(from_u8(3)),
        negative_from(41),
    );

    // Divide Positive by Negative
    assert_eq(
        from_u8(123).div(negative_from(3)),
        negative_from(41),
    );

    // Divide Maximum by 2
    assert_eq(i8::max().div(from_u8(2)), from_u8(63));

    // Divide Minimum by 2
    assert_eq(
        i8::min().div(from_u8(2)),
        negative_from(64),
    );

    // Round towards zero
    assert_eq(from_u8(123).div(from_u8(10)), from_u8(12));
    assert_eq(
        negative_from(123).div(from_u8(10)),
        negative_from(12),
    );
}

#[test, expected_failure(abort_code = i8::EDivByZero, location = i8)]
fun test_div_by_zero() {
    from_u8(123).div(from_u8(0));
}

#[test]
fun test_ceil_div() {
    // Basic Positive Even Division
    assert_eq(from_u8(10).div_up(from_u8(2)), from_u8(5));

    // Basic Positive Division Round Up
    assert_eq(from_u8(11).div_up(from_u8(2)), from_u8(6));
    // Division of zero
    assert_eq(from_u8(0).div(from_u8(123)), from_u8(0));

    // Divide Two Negative Numbers
    assert_eq(
        negative_from(123).div(negative_from(3)),
        from_u8(41),
    );

    // Divide Negative by Positive
    assert_eq(
        negative_from(123).div(from_u8(3)),
        negative_from(41),
    );

    // Divide Positive by Negative
    assert_eq(
        from_u8(123).div(negative_from(3)),
        negative_from(41),
    );

    // Divide Maximum by 2
    assert_eq(i8::max().div(from_u8(2)), from_u8(63));

    // Divide Minimum by 2
    assert_eq(
        i8::min().div(from_u8(2)),
        negative_from(64),
    );
}

#[test, expected_failure(abort_code = i8::EDivByZero, location = i8)]
fun test_ceil_div_by_zero() {
    from_u8(123).div_up(from_u8(0));
}

#[test]
fun test_wrapping_add() {
    // Basic positive number addition
    assert_eq(from_u8(5).wrapping_add(from_u8(3)), from_u8(8));

    // Adding Zero
    assert_eq(from_u8(42).wrapping_add(from_u8(0)), from_u8(42));

    // Negative number (in two's complement)
    assert_eq(
        negative_from(2).wrapping_add(negative_from(3)),
        negative_from(5),
    );

    // Mixed positive and negative numbers
    assert_eq(
        from_u8(10).wrapping_add(negative_from(15)),
        negative_from(5),
    );
    assert_eq(
        negative_from(10).wrapping_add(from_u8(15)),
        from_u8(5),
    );

    // Maximum overflow
    assert_eq(i8::max().wrapping_add(from_u8(1)), i8::min());
    assert_eq(
        i8::max().wrapping_add(from_u8(5)),
        i8::min().wrapping_add(from_u8(4)),
    );

    // Minimum underflow
    assert_eq(
        i8::min().wrapping_add(negative_from(1)),
        i8::max(),
    );
    assert_eq(
        i8::min().wrapping_add(negative_from(5)),
        i8::max().wrapping_add(negative_from(4)),
    );

    // Maximum + Maximum
    assert_eq(
        i8::max().wrapping_add(i8::max()),
        negative_from(2),
    );

    // Minimum + Minimum
    assert_eq(i8::min().wrapping_add(i8::min()), from_u8(0));

    // Any number - 1 should decrement the number
    assert_eq(
        from_u8(123).wrapping_add(negative_from(1)),
        from_u8(122),
    );

    // Zero + Any number should be the same number
    assert_eq(from_u8(123).wrapping_add(from_u8(0)), from_u8(123));
}

#[test]
fun test_wrapping_sub() {
    // Basic positive subtraction
    assert_eq(from_u8(8).wrapping_sub(from_u8(3)), from_u8(5));

    // Subtracting zero
    assert_eq(from_u8(8).wrapping_sub(from_u8(0)), from_u8(8));
    assert_eq(
        from_u8(0).wrapping_sub(from_u8(8)),
        negative_from(8),
    );
    assert_eq(from_u8(0).wrapping_sub(from_u8(0)), from_u8(0));
    assert_eq(
        negative_from(0).wrapping_sub(from_u8(0)),
        negative_from(0),
    );

    // Subtracting a negative number
    assert_eq(
        negative_from(5).wrapping_sub(negative_from(3)),
        negative_from(2),
    );

    // Positive and negative subtraction
    assert_eq(
        from_u8(5).wrapping_sub(negative_from(3)),
        from_u8(8),
    );
    assert_eq(
        negative_from(5).wrapping_sub(from_u8(3)),
        negative_from(8),
    );

    // Subtracting a larger number
    assert_eq(
        from_u8(8).wrapping_sub(from_u8(11)),
        negative_from(3),
    );

    // Subtracting a negative number from_u8 a positive number
    assert_eq(
        negative_from(5).wrapping_sub(from_u8(3)),
        negative_from(8),
    );

    // Minimum + Max
    assert_eq(i8::max().wrapping_sub(i8::max()), from_u8(0));

    assert_eq(
        i8::max().wrapping_sub(i8::max()).wrapping_sub(i8::max()),
        i8::min().add(from_u8(1)),
    );

    assert_eq(
        i8::max().wrapping_sub(negative_from(1)),
        i8::min(),
    );
    assert_eq(i8::min().wrapping_sub(from_u8(1)), i8::max());
}

#[test]
fun test_mod() {
    // Basic Positive Modulo
    assert_eq(from_u8(10).mod(from_u8(3)), from_u8(1));

    // Modulo of zero
    assert_eq(from_u8(0).mod(from_u8(123)), from_u8(0));

    // Modulo of negative number
    assert_eq(
        negative_from(10).mod(from_u8(3)),
        negative_from(1),
    );

    // Modulo of negative number
    assert_eq(from_u8(10).mod(negative_from(3)), from_u8(1));

    // Modulo of negative number
    assert_eq(
        negative_from(10).mod(negative_from(3)),
        negative_from(1),
    );

    // Modulo of maximum
    assert_eq(i8::max().mod(from_u8(1)), from_u8(0));
    assert_eq(i8::max().mod(from_u8(2)), from_u8(1));

    // Modulo of minimum
    assert_eq(i8::min().mod(from_u8(2)), from_u8(0));
    assert_eq(i8::min().mod(from_u8(1)), from_u8(0));
}

#[test, expected_failure(abort_code = i8::EDivByZero, location = i8)]
fun test_mod_by_zero() {
    from_u8(123).mod(from_u8(0));
}

#[test]
fun test_pow() {
    // Basic Positive Power
    assert_eq(from_u8(2).pow(3), from_u8(8));
    assert_eq(from_u8(2).pow(4), from_u8(16));

    // Power of Zero
    assert_eq(from_u8(2).pow(0), from_u8(1));
    assert_eq(negative_from(2).pow(0), from_u8(1));
    assert_eq(from_u8(0).pow(0), from_u8(1));
    assert_eq(from_u8(0).pow(1), from_u8(0));
    assert_eq(from_u8(0).pow(3), from_u8(0));

    // Power of 1
    assert_eq(from_u8(2).pow(1), from_u8(2));
    assert_eq(from_u8(1).pow(100), from_u8(1));

    // Negative Base
    assert_eq(negative_from(2).pow(3), negative_from(8));
    assert_eq(negative_from(2).pow(0), from_u8(1));
    assert_eq(negative_from(2).pow(1), negative_from(2));
    assert_eq(negative_from(2).pow(4), from_u8(16));
    assert_eq(negative_from(2).pow(3), negative_from(8));
}

#[test]
fun test_and() {
    // Basic Positive And
    assert_eq(from_u8(10).and(from_u8(3)), from_u8(2));

    // And with zero
    assert_eq(from_u8(10).and(from_u8(0)), from_u8(0));
    assert_eq(from_u8(0).and(from_u8(10)), from_u8(0));

    // All bits set
    assert_eq(i8::max().and(i8::max()), i8::max());
    assert_eq(i8::max().and(from_u8(5)), from_u8(5));

    // All bits unset
    assert_eq(i8::min().and(i8::min()), i8::min());
    assert_eq(i8::min().and(from_u8(5)), from_u8(0));

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).and(negative_from(2)),
        negative_from(2),
    );

    // Testing Max and Min
    assert_eq(i8::max().and(i8::min()), from_u8(0));

    // Common Bit pattern
    assert_eq(from_u8(0xF).and(from_u8(0x20)), from_u8(0));
}

#[test]
fun test_or() {
    // Basic Positive Case
    assert_eq(from_u8(5).or(from_u8(3)), from_u8(7));

    // Or with zero
    assert_eq(from_u8(5).or(from_u8(0)), from_u8(5));
    assert_eq(from_u8(0).or(from_u8(5)), from_u8(5));
    assert_eq(from_u8(0).or(from_u8(0)), from_u8(0));

    // All bits set
    assert_eq(i8::max().or(i8::max()), i8::max());
    assert_eq(i8::max().or(from_u8(5)), i8::max());

    // All bits unset
    assert_eq(i8::min().or(i8::min()), i8::min());
    assert_eq(
        i8::min().or(from_u8(5)),
        from_u8(5).add(i8::min()),
    );

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).or(negative_from(2)),
        negative_from(1),
    );

    // Testing Max and Min
    assert_eq(i8::max().or(i8::max()), i8::max());
    assert_eq(i8::min().or(i8::min()), i8::min());
    assert_eq(i8::max().or(i8::min()), negative_from(1));

    // Common Bit pattern
    assert_eq(
        from_u8(0xF).or(from_u8(0x70)).value(),
        0x7F,
    );
}

#[test]
fun test_xor() {
    // Basic Positive Case
    assert_eq(from_u8(5).xor(from_u8(3)), from_u8(6));

    // Xor with zero
    assert_eq(from_u8(5).xor(from_u8(0)), from_u8(5));
    assert_eq(from_u8(0).xor(from_u8(5)), from_u8(5));
    assert_eq(from_u8(0).xor(from_u8(0)), from_u8(0));

    // All bits set
    assert_eq(i8::max().xor(i8::max()), from_u8(0));
    assert_eq(i8::max().xor(from_u8(5)).value(), 0x7A);

    // All bits unset
    assert_eq(i8::min().xor(i8::min()), from_u8(0));
    assert_eq(
        i8::min().xor(from_u8(5)),
        from_u8(5).add(i8::min()),
    );

    // Xor with self
    assert_eq(from_u8(5).xor(from_u8(5)), from_u8(0));

    // Negative number (testing sign bit )
    assert_eq(
        negative_from(1).xor(negative_from(2)),
        from_u8(1),
    );

    // Testing Max and Min
    assert_eq(i8::max().xor(i8::min()), negative_from(1));

    // Common Bit pattern
    assert_eq(
        from_u8(0xF).or(from_u8(0x20)).value(),
        0x2F,
    );
}

#[test]
fun test_not() {
    // Basic Positive Case
    assert_eq(from_u8(5).not(), negative_from(6));

    // Not with zero
    assert_eq(from_u8(0).not(), negative_from(1));

    // All bits set
    assert_eq(i8::max().not(), i8::min());

    // All bits unset
    assert_eq(i8::min().not(), i8::max());

    // All ones (-1)
    assert_eq(negative_from(1).not(), from_u8(0));

    assert_eq(negative_from(2).not(), from_u8(1));

    // Common Bit pattern
    assert_eq(from_u8(0xF).not().value(), 0xF0);

    // Common numbers
    assert_eq(from_u8(0x12).not().value(), 0xED);
}

#[test]
fun test_shr() {
    assert_eq(negative_from(10).shr(1), negative_from(5));
    assert_eq(negative_from(25).shr(3), negative_from(4));
    assert_eq(
        negative_from(128).shr(1),
        negative_from(64),
    );
    assert_eq(
        negative_from(124).shr(7),
        negative_from(1),
    );
    assert_eq(
        negative_from(98).shr(7),
        negative_from(1),
    );
    assert_eq(negative_from(42).shr(7), negative_from(1));
    assert_eq(negative_from(0).shr(7), negative_from(0));
    assert_eq(from_u8(0).shr(4), from_u8(0));
}

#[test]
fun test_shl() {
    // Basic Positive Case
    assert_eq(from_u8(1).shl(1), from_u8(2));
    assert_eq(from_u8(1).shl(2), from_u8(4));

    // Shift with multiple bit sets
    assert_eq(from_u8(5).shl(1), from_u8(10));
    assert_eq(from_u8(5).shl(2), from_u8(20));

    // Shift Zero
    assert_eq(from_u8(0).shl(1), from_u8(0));
    assert_eq(from_u8(0).shl(7), from_u8(0));

    // Negative number
    assert_eq(negative_from(1).shl(1), negative_from(2));
    assert_eq(negative_from(1).shl(2), negative_from(4));

    // Edge Cases Max and Min
    assert_eq(i8::max().shl(1), negative_from(2));
    assert_eq(i8::min().shl(1), from_u8(0));

    // Maximum valid shift
    assert_eq(from_u8(1).shl(6).value(), 0x40);
    assert_eq(from_u8(1).shl(7), i8::min());

    // Boundary shifts do not overflow
    assert_eq(from_u8(0x1).shl(5).value(), 0x20);
}

#[test, expected_failure(abort_code = i8::EInvalidBitShift, location = i8)]
fun test_shl_overflow() {
    from_u8(1).shl(32);
}

#[test, expected_failure(abort_code = i8::EInvalidBitShift, location = i8)]
fun test_shr_overflow() {
    from_u8(1).shr(32);
}
