# Readme

## To run the experiment webserver and see results, run the following commands:

```bash
cd experiments
source ../codebleu-main/venv/bin/activate  # Activate the virtual environment (if not already active)
python demo_workflow.py
```

This will start the webserver and display the results dashboard.

## Kill server

```bash
lsof -ti:8000 | xargs kill -9
```

---

## More: Testing the Code

For detailed instructions on how to run tests, interpret results, and customize testing, see [README_TESTING.md](./README_TESTING.md).

- `README.md`: Project overview and main usage instructions (this file)
- `README_TESTING.md`: In-depth guide for running and understanding tests
