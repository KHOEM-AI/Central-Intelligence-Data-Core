import io
import os
import tempfile
import unittest

import todo


class DbTests(unittest.TestCase):
    def setUp(self):
        self.db = todo.connect()

    def test_add_and_list(self):
        a = todo.add(self.db, "  first  ")
        todo.add(self.db, "second")
        self.assertEqual(todo.list_tasks(self.db), [(a, "first", 0), (a + 1, "second", 0)])

    def test_empty_title_rejected(self):
        with self.assertRaises(todo.TodoError):
            todo.add(self.db, "   ")

    def test_done_hides_task_unless_all(self):
        a = todo.add(self.db, "x")
        todo.mark_done(self.db, a)
        self.assertEqual(todo.list_tasks(self.db), [])
        self.assertEqual(todo.list_tasks(self.db, include_done=True), [(a, "x", 1)])

    def test_missing_id(self):
        with self.assertRaises(todo.TodoError):
            todo.mark_done(self.db, 999)
        with self.assertRaises(todo.TodoError):
            todo.remove(self.db, 999)

    def test_remove(self):
        a = todo.add(self.db, "x")
        todo.remove(self.db, a)
        self.assertEqual(todo.list_tasks(self.db, include_done=True), [])

    def test_sql_injection_is_just_text(self):
        todo.add(self.db, "x'); DROP TABLE tasks; --")
        self.assertEqual(len(todo.list_tasks(self.db)), 1)


class CliTests(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.dir.name, "t.db")

    def tearDown(self):
        self.dir.cleanup()

    def run_cli(self, *argv):
        out = io.StringIO()
        code = todo.main(["--db", self.path, *argv], out=out)
        return code, out.getvalue()

    def test_roundtrip_persists_between_runs(self):
        self.assertEqual(self.run_cli("add", "milk"), (0, "added #1\n"))
        self.assertEqual(self.run_cli("list"), (0, "1 [ ] milk\n"))
        self.assertEqual(self.run_cli("done", "1")[0], 0)
        self.assertEqual(self.run_cli("list"), (0, ""))
        self.assertEqual(self.run_cli("list", "--all"), (0, "1 [x] milk\n"))

    def test_missing_id_exit_code(self):
        self.assertEqual(self.run_cli("rm", "42")[0], 1)

    def test_bad_usage_exit_code(self):
        with self.assertRaises(SystemExit) as cm:
            self.run_cli("done", "not-a-number")
        self.assertEqual(cm.exception.code, 2)


if __name__ == "__main__":
    unittest.main()
