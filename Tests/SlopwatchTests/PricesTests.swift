import Foundation
import Testing
@testable import Slopwatch

@Test func catalogLoaded() throws {
    #expect(Pricing.standard.models.count >= 40)
    #expect(Pricing.standard.rate(for: "gpt-6.2-astra")?.input == 8)
}

@Test func invalidPriceRows() throws {
    let table = Pricing(table: "bad\t-1\t1\t1\t1\t1\tflat\nshort\t1")
    #expect(table.models.isEmpty)
}

@Test func claudeDatedAlias() throws {
    #expect(Pricing.standard.rate(for: "claude-opus-4-5-20251101")?.output == 25)
}

@Test func openAIDatedAlias() throws {
    #expect(Pricing.standard.rate(for: "gpt-5.4-2026-03-05")?.input == 2.5)
}

@Test func unknownPrice() throws {
    #expect(Pricing.standard.rate(for: "gpt-6-astra-next") == nil)
    #expect(Pricing.standard.rate(for: "codex-auto-review") == nil)
}

@Test func weightedCosts() throws {
    let rate = try #require(Pricing.standard.rate(for: "claude-opus-5-5"))
    let t = Tokens(input: 1_000_000, read: 1_000_000, shortWrite: 1_000_000, longWrite: 1_000_000, output: 1_000_000)
    #expect(abs(rate.dollars(for: t) - 37.2) < 0.000001)
}

@Test(arguments: ["gpt-6.2-astra", "gpt-6.3-astra"])
func astraRatesAtContextThreshold(model: String) throws {
    let rate = try #require(Pricing.standard.rate(for: model))
    let short = Tokens(input: 122_000, read: 50_000, shortWrite: 50_000, longWrite: 50_000, output: 100_000)
    let long = Tokens(input: 122_001, read: 50_000, shortWrite: 50_000, longWrite: 50_000, output: 100_000)
    #expect(abs(rate.dollars(for: short) - 6.496) < 0.000001)
    #expect(abs(rate.dollars(for: long) - 10.992016) < 0.000001)
}

@Test(arguments: [
    ("global.anthropic.claude-fable-5-2", 40.0),
    ("global.anthropic.claude-opus-5-6", 20.0),
    ("global.anthropic.claude-sonnet-5-6", 10.0),
    ("anthropic.claude-opus-5-5", 20.0),
    ("anthropic.claude-sonnet-5-5", 10.0),
])
func bedrockModelIDsUseStandardClaudeRates(model: String, output: Double) {
    #expect(Pricing.standard.rate(for: model)?.output == output)
}

@Test(arguments: [("claude-opus-5-6", 37.2), ("claude-sonnet-5-6", 18.6)])
func claude56StandardRates(model: String, expected: Double) throws {
    let rate = try #require(Pricing.standard.rate(for: model))
    let tokens = Tokens(input: 250_000, read: 250_000, shortWrite: 250_000, longWrite: 250_000, output: 250_000)
    #expect(abs(rate.dollars(for: tokens) - expected / 4) < 0.000001)
}

@Test func solStandardPriceAndAlias() throws {
    let tokens = Tokens(input: 100_000, read: 50_000, shortWrite: 25_000, longWrite: 25_000, output: 100_000)
    for model in ["gpt-5.6-sol", "gpt-5.6"] {
        let rate = try #require(Pricing.standard.rate(for: model))
        #expect(abs(rate.dollars(for: tokens) - 3.99375) < 0.000001)
    }
}

@Test(arguments: [("gpt-6-cyber", 16.29, 27.58004), ("gpt-6.2-cyber", 32.48, 54.96008)])
func cyberCacheTiersByContext(model: String, shortCost: Double, longCost: Double) throws {
    let rate = try #require(Pricing.standard.rate(for: model))
    let short = Tokens(input: 122_000, read: 50_000, shortWrite: 50_000, longWrite: 50_000, output: 100_000)
    let long = Tokens(input: 122_001, read: 50_000, shortWrite: 50_000, longWrite: 50_000, output: 100_000)
    #expect(abs(rate.dollars(for: short) - shortCost) < 0.000001)
    #expect(abs(rate.dollars(for: long) - longCost) < 0.000001)
}

@Test func haikuTier() throws {
    let rate = try #require(Pricing.standard.rate(for: "claude-haiku-5-5"))
    #expect(abs(rate.dollars(for: Tokens(input: 200_000)) - 0.1) < 0.000001)
}

@Test(arguments: ["anthropic.claude-haiku-5-5", "global.anthropic.claude-haiku-5-5"])
func haikuBedrockModelIDsUseStandardClaudeRates(model: String) throws {
    let rate = try #require(Pricing.standard.rate(for: model))
    let short = Tokens(input: 25_000, read: 25_000, shortWrite: 25_000, longWrite: 25_000, output: 10_000)
    let long = Tokens(input: 25_000, read: 25_001, shortWrite: 25_000, longWrite: 25_000, output: 10_000)
    #expect(abs(rate.dollars(for: short) - 0.015875) < 0.000001)
    #expect(abs(rate.dollars(for: long) - 0.07937505) < 0.000001)
}

@Test func partialDisplay() throws {
    #expect(Display.estimate(Activity(tokens: 10, unpriced: 10)) == "Unpriced")
    #expect(Display.estimate(Activity(tokens: 10, unpriced: 5, dollars: 1)) == "$1.00+")
    #expect(Display.money(0.0001) == "<$0.01")
}
