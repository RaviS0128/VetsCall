using System.Collections.Generic;

namespace VetsCall.BAL
{
    public class TemplateMergeEngine
    {
        public string Merge(string template, Dictionary<string, string> tokens)
        {
            string result = template ?? "";
            foreach (var kv in tokens) result = result.Replace("$$" + kv.Key + "$$", kv.Value ?? "");
            return result;
        }
    }
}