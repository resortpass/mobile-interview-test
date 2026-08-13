import Foundation

var formatter = NumberFormatter()

/**
 This is a utility for formatting Float/Double variables for display purposes
 */
func formatDecimal(number: Double, decimalPlaces: Int = 0) -> String {
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = decimalPlaces
    let num = NSNumber(value: number)
    return formatter.string(from: num)!
}
