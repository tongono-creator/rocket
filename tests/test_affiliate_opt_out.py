import json
import unittest
from pathlib import Path

from affiliate_post_policy import affiliate_skip_reason

CONFIG = json.loads((Path(__file__).parents[1] / "auto_affiliate_config.json").read_text(encoding="utf-8"))["facebook"]


class OptOutTest(unittest.TestCase):
    def test_listed_posts_are_skipped(self):
        self.assertTrue(CONFIG["no_affiliate_post_ids"])
        for post_id in CONFIG["no_affiliate_post_ids"]:
            self.assertEqual(affiliate_skip_reason({"id": post_id}, CONFIG), "affiliate_opted_out")

    def test_other_posts_still_get_comments(self):
        self.assertIsNone(affiliate_skip_reason({"id": "111830598532037_1", "aliases": ["2"]}, CONFIG))
        self.assertIsNone(affiliate_skip_reason({"id": "111830598532037_1"}, {}))


if __name__ == "__main__":
    unittest.main()
