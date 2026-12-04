import Std
namespace Livnium.RemainingProducts
-- Complete native PNG fixture streams plus RGBA bytes decoded from the saved files.
def originalPng : List UInt8 := [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 8, 6, 0, 0, 0, 244, 34, 127, 138, 0, 0, 0, 20, 73, 68, 65, 84, 120, 1, 1, 9, 0, 246, 255, 0, 255, 0, 0, 255, 0, 0, 255, 255, 15, 249, 3, 253, 166, 46, 112, 81, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
def optimizedPng : List UInt8 := [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 8, 6, 0, 0, 0, 244, 34, 127, 138, 0, 0, 0, 17, 73, 68, 65, 84, 120, 218, 99, 248, 207, 192, 240, 159, 129, 225, 255, 127, 0, 15, 249, 3, 253, 21, 16, 225, 164, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
def quantizedPng : List UInt8 := [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 1, 3, 0, 0, 0, 206, 236, 237, 201, 0, 0, 0, 3, 80, 76, 84, 69, 0, 0, 255, 138, 120, 210, 87, 0, 0, 0, 1, 116, 82, 78, 83, 255, 109, 228, 55, 235, 0, 0, 0, 10, 73, 68, 65, 84, 120, 218, 99, 96, 0, 0, 0, 2, 0, 1, 229, 39, 222, 252, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
def originalPixels : List UInt8 := [255, 0, 0, 255, 0, 0, 255, 255]
def optimizedPixels : List UInt8 := [255, 0, 0, 255, 0, 0, 255, 255]
def quantizedPixels : List UInt8 := [0, 0, 255, 255, 0, 0, 255, 255]
theorem losslessPngFixture : originalPixels = optimizedPixels ∧ originalPng ≠ optimizedPng ∧ originalPng.length = 77 ∧ optimizedPng.length = 74 := by decide
theorem quantizedPngFixture : quantizedPixels ≠ originalPixels ∧ quantizedPng.length = 95 ∧ quantizedPixels = [0, 0, 255, 255, 0, 0, 255, 255] := by decide
end Livnium.RemainingProducts
