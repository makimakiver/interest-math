module interest_math::i16;

use interest_math::{int_macro as macro, uint_macro};

// === Constants ===

const MAX_U16: u16 = 0xFFFF;

const MAX_POSITIVE: u16 = 0x7FFF;

const MIN_NEGATIVE: u16 = 0x8000;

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

public struct I16 has copy, drop, store {
    value: u16,
}

// === Public Functions ===

public fun value(self: I16): u16 {
    macro::value!(self)
}

public fun zero(): I16 {
    I16 { value: 0 }
}

public fun max(): I16 {
    I16 { value: MAX_POSITIVE }
}

public fun min(): I16 {
    I16 { value: MIN_NEGATIVE }
}

// adding from_u16, and from_u8

public fun from_u8(value: u8): I16 {
    I16 { value: check_overflow_and_return(value as u16) }
}

public fun from_u16(value: u16): I16 {
    I16 { value: check_overflow_and_return(value) }
}

public fun from_u32(value: u32): I16 {
    I16 { value: check_overflow_and_return(value as u16) }
}

public fun from_u64(value: u64): I16 {
    I16 { value: check_overflow_and_return(value as u16) }
}

public fun from_u128(value: u128): I16 {
    I16 { value: check_overflow_and_return(value as u16) }
}

public fun negative_from_u8(value: u8): I16 {
    negative_from_u16(value as u16)
}

public fun negative_from_u16(value: u16): I16 {
    if (value == 0) return zero();

    I16 {
        value: not_u16(check_underflow_and_return(value as u16)) + 1 | MIN_NEGATIVE,
    }
}

public fun negative_from_u32(value: u32): I16 {
    negative_from_u16(value as u16)
}

public fun negative_from_u64(value: u64): I16 {
    negative_from_u16(value as u16)
}

public fun negative_from_u128(value: u128): I16 {
    negative_from_u16(value as u16)
}

public fun to_u16(self: I16): u16 {
    self.check_is_positive_and_return_value() as u16
}

public fun to_u32(self: I16): u32 {
    self.check_is_positive_and_return_value() as u32
}

public fun to_u64(self: I16): u64 {
    self.check_is_positive_and_return_value() as u64
}

public fun to_u128(self: I16): u128 {
    self.check_is_positive_and_return_value() as u128
}

public fun truncate_to_u8(self: I16): u8 {
    ((self.value & 0xFF) as u8)
}

public fun is_negative(self: I16): bool {
    macro::is_negative!(self, MIN_NEGATIVE)
}

public fun is_positive(self: I16): bool {
    macro::is_positive!(self, MIN_NEGATIVE)
}

public fun is_zero(self: I16): bool {
    self.value == 0
}

public fun abs(self: I16): I16 {
    if (self.is_negative()) {
        assert!(self.value > MIN_NEGATIVE, EUnderflow);
        I16 { value: not_u16(self.value - 1) }
    } else {
        self
    }
}

public fun eq(self: I16, other: I16): bool {
    self.compare(other) == Compare::Equal
}

public fun lt(self: I16, other: I16): bool {
    self.compare(other) == Compare::Less
}

public fun gt(self: I16, other: I16): bool {
    self.compare(other) == Compare::Greater
}

public fun lte(self: I16, other: I16): bool {
    let pred = self.compare(other);
    pred == Compare::Less || pred == Compare::Equal
}

public fun gte(self: I16, other: I16): bool {
    let pred = self.compare(other);
    pred == Compare::Greater || pred == Compare::Equal
}

public fun add(self: I16, other: I16): I16 {
    macro::add!(self, other, EOverflow)
}

public fun sub(self: I16, other: I16): I16 {
    self.add(I16 { value: not_u16(other.value) }.wrapping_add(from_u16(1)))
}

public fun mul(self: I16, other: I16): I16 {
    if (self.value == 0 || other.value == 0) return zero();

    if (self.is_positive() != other.is_positive()) {
        negative_from_u16(self.abs_unchecked_u16() * other.abs_unchecked_u16())
    } else {
        from_u16(self.abs_unchecked_u16() * other.abs_unchecked_u16())
    }
}

// @dev div is the same as floor_div
public fun div(self: I16, other: I16): I16 {
    assert!(other.value != 0, EDivByZero);

    if (self.is_positive() != other.is_positive()) {
        negative_from_u16(self.abs_unchecked_u16() / other.abs_unchecked_u16())
    } else {
        from_u16(self.abs_unchecked_u16() / other.abs_unchecked_u16())
    }
}

public fun div_up(self: I16, other: I16): I16 {
    assert!(other.value != 0, EDivByZero);

    if (self.is_positive() != other.is_positive()) {
        negative_from_u16(
            uint_macro::div_up!(self.abs_unchecked_u16(), other.abs_unchecked_u16()),
        )
    } else {
        from_u16(
            uint_macro::div_up!(self.abs_unchecked_u16(), other.abs_unchecked_u16()),
        )
    }
}

public fun mod(self: I16, other: I16): I16 {
    assert!(other.value != 0, EDivByZero);

    let other_abs = other.abs_unchecked_u16();

    if (self.is_negative()) {
        negative_from_u16(self.abs_unchecked_u16() % other_abs)
    } else {
        from_u16(self.value % other_abs)
    }
}

public fun pow(self: I16, exponent: u16): I16 {
    let result = uint_macro::pow!<u16>(self.abs().value as u64, exponent);

    if (self.is_negative() && exponent % 2 != 0) negative_from_u16(result)
    else from_u16(result)
}

public fun wrapping_add(self: I16, other: I16): I16 {
    I16 {
        value: if (self.value > (MAX_U16 - other.value)) {
            self.value - (MAX_U16 - other.value) - 1
        } else {
            self.value + other.value
        },
    }
}

public fun wrapping_sub(self: I16, other: I16): I16 {
    self.wrapping_add(I16 { value: not_u16(other.value) }.wrapping_add(from_u16(1)))
}

public fun and(self: I16, other: I16): I16 {
    I16 { value: self.value & other.value }
}

public fun or(self: I16, other: I16): I16 {
    I16 { value: self.value | other.value }
}

public fun xor(self: I16, other: I16): I16 {
    I16 { value: self.value ^ other.value }
}

public fun not(self: I16): I16 {
    I16 { value: not_u16(self.value) }
}

public fun shr(self: I16, rhs: u8): I16 {
    assert!(rhs < 16, EInvalidBitShift);

    if (rhs == 0) return self;

    if (self.is_positive()) {
        I16 { value: self.value >> rhs }
    } else {
        I16 { value: self.value >> rhs | MAX_U16 << (16 - rhs) }
    }
}

public fun shl(self: I16, lhs: u8): I16 {
    assert!(lhs < 16, EInvalidBitShift);

    I16 { value: self.value << lhs }
}

// === Private Functions ===

fun abs_unchecked_u16(self: I16): u16 {
    if (self.is_positive()) {
        self.value
    } else {
        not_u16(self.value - 1)
    }
}

fun compare(self: I16, other: I16): Compare {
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

fun sign(self: I16): u8 {
    (self.value >> 15) as u8
}

fun not_u16(value: u16): u16 {
    value ^ MAX_U16
}

fun check_is_positive_and_return_value(self: I16): u16 {
    assert!(self.is_positive(), EUnderflow);
    self.value
}

fun check_overflow(value: u16) {
    assert!(MAX_POSITIVE >= value, EOverflow);
}

fun check_underflow(value: u16) {
    assert!(MIN_NEGATIVE >= value, EUnderflow);
}

fun check_overflow_and_return(value: u16): u16 {
    check_overflow(value);
    value
}

fun check_underflow_and_return(value: u16): u16 {
    check_underflow(value);
    value
}

