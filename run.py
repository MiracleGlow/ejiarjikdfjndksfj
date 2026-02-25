import os
from app import create_app

app = create_app()

if __name__ == '__main__':
    # NOTE: Scheduler is now run as separate process for production
    # For development with scheduler, run in separate terminal:
    #   python app/scheduler.py
    # Or uncomment the following lines to run scheduler in dev mode:
    
    # from app.scheduler import start_reminder_scheduler
    # if not os.environ.get('WERKZEUG_RUN_MAIN'):
    #     start_reminder_scheduler(app)
    
    app.run(debug=True, host='0.0.0.0', port=6700)
