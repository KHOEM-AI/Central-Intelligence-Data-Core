import unittest
from app import connect, add, all_notes


class T(unittest.TestCase):
    def test_add(self):
        db = connect()
        add(db, "x")
        self.assertEqual(all_notes(db), [(1, "x")])


if __name__ == "__main__":
    unittest.main()
