module interest_math::i8;

use interest_math::{int_macro as macro, uint_macro};

// === Constants ===

const MAX_U8: u8 = 0xFF;

const MAX_POSITIVE: u8 = 0x7F;

const MIN_NEGATIVE: u8 = 0x80;

// === Errors ===

const EOverflow: u64 = 0;

const EUnderflow: u64 = 1;

const EDivByZero: u64 = 2;

const EInvalidBitShift: u64 = 3;

// === Structs ===

public enum Compare has copy, drop, store {
    Less,
    Equal,
    Greater,
}

public struct I8 has copy, drop, store {
    value: u8,
}

// === Public Functions ===

public fun value(self: I8): u8 {
    macro::value!(self)
}

public fun zero(): I8 {
    I8 { value: 0 }
}

public fun max(): I8 {
    I8 { value: MAX_POSITIVE }
}

public fun min(): I8 {
    I8 { value: MIN_NEGATIVE }
}

// adding from_u8, and from_u8

public fun from_u8(value: u8): I8 {
    I8 { value: check_overflow_and_return(value) }
}

public fun from_u16(value: u16): I8 {
    I8 { value: check_overflow_and_return(value as u8) }
}

public fun from_u32(value: u32): I8 {
    I8 { value: check_overflow_and_return(value as u8) }
}

public fun from_u64(value: u64): I8 {
    I8 { value: check_overflow_and_return(value as u8) }
}

public fun from_u128(value: u128): I8 {
    I8 { value: check_overflow_and_return(value as u8) }
}

public fun negative_from_u8(value: u8): I8 {
    if (value == 0) return zero();

    I8 {
        value: not_u8(check_underflow_and_return(value as u8)) + 1 | MIN_NEGATIVE,
    }
}

public fun negative_from_u16(value: u8): I8 {
    negative_from_u8(value as u8)
}

public fun negative_from_u32(value: u32): I8 {
    negative_from_u8(value as u8)
}

public fun negative_from_u64(value: u64): I8 {
    negative_from_u8(value as u8)
}

public fun negative_from_u128(value: u128): I8 {
    negative_from_u8(value as u8)
}

public fun to_u16(self: I8): u16 {
    self.check_is_positive_and_return_value() as u16
}

public fun to_u32(self: I8): u32 {
    self.check_is_positive_and_return_value() as u32
}

public fun to_u64(self: I8): u64 {
    self.check_is_positive_and_return_value() as u64
}

public fun to_u128(self: I8): u128 {
    self.check_is_positive_and_return_value() as u128
}

public fun is_negative(self: I8): bool {
    macro::is_negative!(self, MIN_NEGATIVE)
}

public fun is_positive(self: I8): bool {
    macro::is_positive!(self, MIN_NEGATIVE)
}

public fun is_zero(self: I8): bool {
    self.value == 0
}

public fun abs(self: I8): I8 {
    if (self.is_negative()) {
        assert!(self.value > MIN_NEGATIVE, EUnderflow);
        I8 { value: not_u8(self.value - 1) }
    } else {
        self
    }
}

public fun eq(self: I8, other: I8): bool {
    self.compare(other) == Compare::Equal
}

public fun lt(self: I8, other: I8): bool {
    self.compare(other) == Compare::Less
}

public fun gt(self: I8, other: I8): bool {
    self.compare(other) == Compare::Greater
}

public fun lte(self: I8, other: I8): bool {
    let pred = self.compare(other);
    pred == Compare::Less || pred == Compare::Equal
}

public fun gte(self: I8, other: I8): bool {
    let pred = self.compare(other);
    pred == Compare::Greater || pred == Compare::Equal
}

public fun add(self: I8, other: I8): I8 {
    macro::add!(self, other, EOverflow)
}

public fun sub(self: I8, other: I8): I8 {
    self.add(I8 { value: not_u8(other.value) }.wrapping_add(from_u8(1)))
}

public fun mul(self: I8, other: I8): I8 {
    if (self.value == 0 || other.value == 0) return zero();

    if (self.is_positive() != other.is_positive()) {
        negative_from_u8(self.abs_unchecked_u8() * other.abs_unchecked_u8())
    } else {
        from_u8(self.abs_unchecked_u8() * other.abs_unchecked_u8())
    }
}

// @dev div is the same as floor_div
public fun div(self: I8, other: I8): I8 {
    assert!(other.value != 0, EDivByZero);

    if (self.is_positive() != other.is_positive()) {
        negative_from_u8(self.abs_unchecked_u8() / other.abs_unchecked_u8())
    } else {
        from_u8(self.abs_unchecked_u8() / other.abs_unchecked_u8())
    }
}

public fun div_up(self: I8, other: I8): I8 {
    assert!(other.value != 0, EDivByZero);

    if (self.is_positive() != other.is_positive()) {
        negative_from_u8(
            uint_macro::div_up!(self.abs_unchecked_u8(), other.abs_unchecked_u8()),
        )
    } else {
        from_u8(
            uint_macro::div_up!(self.abs_unchecked_u8(), other.abs_unchecked_u8()),
        )
    }
}

public fun mod(self: I8, other: I8): I8 {
    assert!(other.value != 0, EDivByZero);

    let other_abs = other.abs_unchecked_u8();

    if (self.is_negative()) {
        negative_from_u8(self.abs_unchecked_u8() % other_abs)
    } else {
        from_u8(self.value % other_abs)
    }
}

public fun pow(self: I8, exponent: u8): I8 {
    let result = uint_macro::pow!<u8>(self.abs().value as u64, exponent);

    if (self.is_negative() && exponent % 2 != 0) negative_from_u8(result)
    else from_u8(result)
}

public fun wrapping_add(self: I8, other: I8): I8 {
    I8 {
        value: if (self.value > (MAX_U8 - other.value)) {
            self.value - (MAX_U8 - other.value) - 1
        } else {
            self.value + other.value
        },
    }
}

public fun wrapping_sub(self: I8, other: I8): I8 {
    self.wrapping_add(I8 { value: not_u8(other.value) }.wrapping_add(from_u8(1)))
}

public fun and(self: I8, other: I8): I8 {
    I8 { value: self.value & other.value }
}

public fun or(self: I8, other: I8): I8 {
    I8 { value: self.value | other.value }
}

public fun xor(self: I8, other: I8): I8 {
    I8 { value: self.value ^ other.value }
}

public fun not(self: I8): I8 {
    I8 { value: not_u8(self.value) }
}

public fun shr(self: I8, rhs: u8): I8 {
    assert!(rhs < 8, EInvalidBitShift);

    if (rhs == 0) return self;

    if (self.is_positive()) {
        I8 { value: self.value >> rhs }
    } else {
        I8 { value: self.value >> rhs | MAX_U8 << (8 - rhs) }
    }
}

public fun shl(self: I8, lhs: u8): I8 {
    assert!(lhs < 8, EInvalidBitShift);

    I8 { value: self.value << lhs }
}

// === Private Functions ===

fun abs_unchecked_u8(self: I8): u8 {
    if (self.is_positive()) {
        self.value
    } else {
        not_u8(self.value - 1)
    }
}

fun compare(self: I8, other: I8): Compare {
    if (self.value == other.value) return Compare::Equal;

    if (self.is_positive()) {
        if (other.is_positive()) {
            return if (self.value > other.value) Compare::Greater
            else Compare::Less
        } else {
            return Compare::Greater
        }
    } else {
        if (other.is_positive()) {
            return Compare::Less
        } else {
            return if (self.abs().value > other.abs().value) Compare::Less
            else Compare::Greater
        }
    }
}

fun sign(self: I8): u8 {
    (self.value >> 7) as u8
}

fun not_u8(value: u8): u8 {
    value ^ MAX_U8
}

fun check_is_positive_and_return_value(self: I8): u8 {
    assert!(self.is_positive(), EUnderflow);
    self.value
}

fun check_overflow(value: u8) {
    assert!(MAX_POSITIVE >= value, EOverflow);
}

fun check_underflow(value: u8) {
    assert!(MIN_NEGATIVE >= value, EUnderflow);
}

fun check_overflow_and_return(value: u8): u8 {
    check_overflow(value);
    value
}

fun check_underflow_and_return(value: u8): u8 {
    check_underflow(value);
    value
}

