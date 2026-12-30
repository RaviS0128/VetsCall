using System;

namespace VetsCall.BAL
{
    public static class FormularyCalculator
    {
        public static (decimal TotalMg, decimal Units, bool IsSafe, string Label) Calculate(
            decimal weightKg, decimal doseMgKg, decimal minMgKg, decimal maxMgKg,
            decimal strengthMgPerUnit, string form, string route, string frequency)
        {
            decimal totalMg = Math.Round(weightKg * doseMgKg, 2);
            decimal units = Math.Round(totalMg / strengthMgPerUnit, 2);
            bool safe = totalMg >= (weightKg * minMgKg) && totalMg <= (weightKg * maxMgKg);
            string label = $"Give {units:0.##} {form} ({totalMg:0.##} mg) via {route} — {frequency}";
            return (totalMg, units, safe, label);
        }
    }
}