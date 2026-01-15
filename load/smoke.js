import http from 'k6/http';
import { sleep, check } from 'k6';

export const options = {
  vus: 5,
  duration: '30s'
};

export default function () {
  let r1 = http.get('http://app:8080/work');
  check(r1, { 'status 200': (r) => r.status === 200 });
  if (__ITER % 5 === 0) {
    http.get('http://app:8080/maybe');
  }
  sleep(0.5);
}
