#!/usr/bin/env python3

import logging
import random
import time

logging.basicConfig(
    format='%(asctime)s %(levelname)s %(message)s',
    level=logging.INFO,
)

MESSAGES = [
    (logging.info, 'Hello there!!'),
    (logging.warning, 'Hmmm....something strange'),
    (logging.error, 'OH NO!!!!!!'),
]

while True:
    number = random.randrange(0, 4)
    if number < 3:
        log_func, message = MESSAGES[number]
        log_func(message)
    else:
        logging.exception(Exception('this is exception'))
    time.sleep(1)
