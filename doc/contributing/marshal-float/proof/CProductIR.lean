-- Generated from the three compiled arm64 product helpers; do not edit.
namespace MarshalFloat.CProduct
def product (high low y : Nat) : Nat × Nat :=
  let v0 := high
  let v1 := y
  let v2 := ((v1 * v0) % 2^128)
  let v3 := (v2 % 2^64)
  let v4 := low
  let v5 := ((v1 * v4) % 2^128)
  let v6 := (v5 / 2^64)
  let v7 := (v6 % 2^64)
  let v8 := ((v7 + v3) % 2^64)
  let v9 := (v2 / 2^64)
  let v10 := (v9 % 2^64)
  let v11 := if v8 < v3 then 1 else 0
  let v12 := v11
  let v13 := ((v12 + v10) % 2^64)
  (v13, v8)
def tail (x y c : Nat) : Nat :=
  let v0 := x
  let v1 := y
  let v2 := ((v1 * v0) % 2^128)
  let v3 := c
  let v4 := ((v2 + v3) % 2^128)
  let v5 := (v4 / 2^64)
  let v6 := (v5 % 2^64)
  v6
def tenth (x : Nat) : Nat :=
  let v0 := x
  let v1 := ((v0 * 1844674407370955162) % 2^128)
  let v2 := (v1 / 2^64)
  let v3 := (v2 % 2^64)
  v3
end MarshalFloat.CProduct
