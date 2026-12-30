using System.Collections.Generic;
using System.Xml.Linq;

namespace VetsCall.BAL.Services
{
    public class IdexxXmlParser
    {
        public Dictionary<string, string> ParseResults(string xmlContent)
        {
            var dict = new Dictionary<string, string>();
            var doc = XDocument.Parse(xmlContent);
            foreach (var el in doc.Descendants("Result"))
            {
                string key = el.Attribute("Parameter")?.Value;
                string val = el.Attribute("Value")?.Value;
                if (!string.IsNullOrEmpty(key)) dict[key] = val;
            }
            return dict;
        }
    }
}