import unittest

from app.diagnosis.predict import MODEL_CLASSES, _load_model_labels
from app.knowledge.disease_db import DISEASE_DATABASE


class DiseaseModelLabelTests(unittest.TestCase):
    def test_model_outputs_have_a_unique_label_and_knowledge_entry(self):
        labels = _load_model_labels()

        self.assertEqual(len(labels), 38)
        self.assertEqual(len(set(labels)), 38)
        self.assertEqual(set(labels), set(MODEL_CLASSES))
        self.assertTrue(set(labels).issubset(DISEASE_DATABASE))


if __name__ == "__main__":
    unittest.main()
