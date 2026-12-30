namespace VetsCall.BAL.Models
{
    public class GstTaxBreakdown
    {
        public decimal MrpTotal { get; set; }
        public decimal TaxableValue { get; set; }
        public decimal CgstAmount { get; set; }
        public decimal SgstAmount { get; set; }
        public decimal IgstAmount { get; set; }
        public bool IsInterState { get; set; }
    }
}