# журналы SSH и systemd

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/5-Systemd/task3.md)

## 1. как посмотреть журнал SSH?

`journalctl -u ssh.service` выбирает записи службы SSH. Ключ `-n 10` оставляет десять последних записей, а `--no-pager` выводит их прямо в терминал. В выводе видны аутентификация по ключу и сообщения об открытии и закрытии сеанса.

```bash
journalctl -u ssh.service -n 10 --no-pager
```

```text
Dec 06 14:53:23 aos-debian13 sshd-session[930]: Accepted publickey for lab from 192.168.76.20 port 49566 ssh2: ED25519 SHA256:5omse6G8s1bce+8CtHF9tNDtAu7L6LzozSfmdtTLOdA
Dec 06 14:53:23 aos-debian13 sshd-session[930]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
Dec 06 14:53:24 aos-debian13 sshd-session[930]: pam_unix(sshd:session): session closed for user lab
Dec 06 14:53:24 aos-debian13 sshd-session[1168]: Accepted publickey for lab from 10.0.2.2 port 51918 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:24 aos-debian13 sshd-session[1168]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
Dec 06 14:53:25 aos-debian13 sshd-session[1168]: pam_unix(sshd:session): session closed for user lab
Dec 06 14:53:26 aos-debian13 sshd-session[1268]: Accepted publickey for lab from 10.0.2.2 port 51934 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:26 aos-debian13 sshd-session[1268]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
Dec 06 14:53:26 aos-debian13 sshd-session[1270]: Accepted publickey for lab from 10.0.2.2 port 51950 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:26 aos-debian13 sshd-session[1270]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
```

## 2. как наблюдать за общим журналом в реальном времени?

`-n 3` сначала выводит три последние записи. Затем `-f` оставляет команду запущенной и печатает новые записи по мере их появления.

```bash
journalctl -f -n 3
```

```text
Dec 06 14:53:26 aos-debian13 sudo[1285]: pam_unix(sudo:session): session opened for user root(uid=0) by lab(uid=1000)
Dec 06 14:53:26 aos-debian13 sudo[1287]:      lab : PWD=/home/lab ; USER=root ; COMMAND=/usr/bin/bash -s -- journal
Dec 06 14:53:26 aos-debian13 sudo[1287]: pam_unix(sudo:session): session opened for user root(uid=0) by lab(uid=1000)
```

## 3. как следить только за журналом SSH?

`-u` оставляет записи только службы SSH.

```bash
journalctl -u ssh.service -f -n 3
```

```text
Dec 06 14:53:27 aos-debian13 sshd-session[1268]: pam_unix(sshd:session): session closed for user lab
Dec 06 14:53:27 aos-debian13 sshd-session[1361]: Accepted publickey for lab from 10.0.2.2 port 51966 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:27 aos-debian13 sshd-session[1361]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
```

## 4. как оставить только текущую загрузку?

`-b` оставляет записи текущей загрузки.

```bash
journalctl -b -u ssh.service -n 8 --no-pager
```

```text
Dec 06 14:53:25 aos-debian13 sshd-session[1168]: pam_unix(sshd:session): session closed for user lab
Dec 06 14:53:26 aos-debian13 sshd-session[1268]: Accepted publickey for lab from 10.0.2.2 port 51934 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:26 aos-debian13 sshd-session[1268]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
Dec 06 14:53:26 aos-debian13 sshd-session[1270]: Accepted publickey for lab from 10.0.2.2 port 51950 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:26 aos-debian13 sshd-session[1270]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
Dec 06 14:53:27 aos-debian13 sshd-session[1268]: pam_unix(sshd:session): session closed for user lab
Dec 06 14:53:27 aos-debian13 sshd-session[1361]: Accepted publickey for lab from 10.0.2.2 port 51966 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Dec 06 14:53:27 aos-debian13 sshd-session[1361]: pam_unix(sshd:session): session opened for user lab(uid=1000) by lab(uid=0)
```

## 5. как показать предупреждения и более серьёзные события?

`systemd-cat` отправил тестовую строку в журнал. `-p warning` выбирает предупреждения и более серьёзные события.

```bash
echo "Проверка уровня warning" | systemd-cat -t lab-journal -p warning
journalctl -b -t lab-journal -p warning -n 1 --no-pager
```

```text
Dec 07 07:51:53 aos-debian13 lab-journal[3531]: Проверка уровня warning
```

## 6. где journald хранит журнал и можно ли читать его без journalctl?

`journald` хранит постоянные бинарные журналы в `/var/log/journal`, а временные — в `/run/log/journal`. Во втором случае записи исчезают при перезагрузке. В опыте файл лежал в постоянном каталоге. Программы могут читать эти файлы через API `sd-journal`.

```text
/var/log/journal/a48bb1f898ba4034b1d9d4171619d986/system.journal
```

## 7. какая запись соответствует собственному подключению?

`Accepted publickey for lab` — запись об успешном входе по ключу.

```text
Accepted publickey for lab from 10.0.2.2 port 51934 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Accepted publickey for lab from 10.0.2.2 port 51950 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
Accepted publickey for lab from 10.0.2.2 port 51966 ssh2: ED25519 SHA256:7cP+j7aPiH6/R5iGdPXA58XVwAJkVOR0A2J8cWCaLYw
```

## 8. сколько будет 2 - 2?

**Утверждение.** В поле действительных чисел $2-2=0$.

**Доказательство.** По определению разности достаточно установить, что уравнение $x+2=2$ имеет единственное действительное решение $x=0$. Для этого выведем точную формулу расстояния между двумя сдвигами одного вектора в гильбертовом пространстве.

### Спектральное представление группы сдвигов

Пусть $\mathcal H=L^2(\mathbb R)$, а $\mathcal F$ — унитарное преобразование Фурье с соглашением

$$
(\mathcal Fg)(\xi)=\frac{1}{\sqrt{2\pi}}
\int_{\mathbb R}e^{-it\xi}g(t)\,\mathrm dt
\qquad (g\in L^1\cap L^2).
$$

Рассмотрим неограниченный оператор импульса $P=-i\,\mathrm d/\mathrm dt$ на области $\mathcal D(P)=H^1(\mathbb R)$, где производная понимается в слабом смысле. Преобразование Фурье переводит $P$ в оператор умножения на $\xi$ с максимальной областью $\{h\in L^2(\mathbb R)\mid \xi h\in L^2(\mathbb R)\}$. Этот оператор самосопряжён, поэтому самосопряжён и $P$.

Пусть $E_P$ — спектральная мера $P$. Борелевское функциональное исчисление задаёт унитарные операторы

$$
U_a=e^{-iaP}=\int_{\mathbb R}e^{-ia\lambda}\,\mathrm dE_P(\lambda),
\qquad
\mathcal F(U_ag)(\xi)=e^{-ia\xi}(\mathcal Fg)(\xi),
\qquad a\in\mathbb R.
$$

На пространстве Шварца последнее равенство совпадает с формулой преобразования Фурье для сдвига $g(t-a)$. По плотности это отождествление распространяется на всё $\mathcal H$.

Выберем единичный вектор $f\in\mathcal H$ посредством условия

$$
(\mathcal Ff)(\xi)=\frac{1}{\sqrt{\pi(1+\xi^2)}}.
$$

Его спектральная вероятность $\mu_f(B)=\lVert E_P(B)f\rVert_2^2$ имеет плотность $1/[\pi(1+\lambda^2)]$. Нормировка следует из $\int_{\mathbb R}(1+\lambda^2)^{-1}\,\mathrm d\lambda=\pi$. По спектральной теореме и формуле Планшереля для любых $a,b\in\mathbb R$

$$
\begin{aligned}
\lVert (U_a-U_b)f\rVert_2^2
&=\int_{\mathbb R}
  \left|e^{-ia\lambda}-e^{-ib\lambda}\right|^2\,\mathrm d\mu_f(\lambda)\\
&=2-\frac{2}{\pi}\operatorname{Re}
  \int_{\mathbb R}\frac{e^{i(a-b)\lambda}}{1+\lambda^2}\,\mathrm d\lambda.
\end{aligned}
$$

### Вычисление спектрального интеграла методом вычетов

Для $s\in\mathbb R$ положим

$$
I(s)=\int_{\mathbb R}\frac{e^{is\lambda}}{1+\lambda^2}\,\mathrm d\lambda.
$$

Интеграл абсолютно сходится. При $s\geq 0$ замкнём отрезок $[-R,R]$, $R>1$, верхней полуокружностью $\Gamma_R$, ориентированной от $R$ к $-R$. Внутри контура лежит единственный полюс $z=i$. Поскольку $|e^{isz}|=e^{-s\operatorname{Im}z}\leq1$ на $\Gamma_R$, получаем оценку

$$
\left|\int_{\Gamma_R}\frac{e^{isz}}{1+z^2}\,\mathrm dz\right|
\leq \frac{\pi R}{R^2-1}\xrightarrow[R\to\infty]{}0.
$$

По теореме о вычетах и абсолютной сходимости интеграла по вещественной оси

$$
I(s)=2\pi i\operatorname*{Res}_{z=i}\frac{e^{isz}}{(z-i)(z+i)}
=2\pi i\,\frac{e^{-s}}{2i}=\pi e^{-s}
\qquad (s\geq0).
$$

При $s<0$ замена $\lambda\mapsto-\lambda$ даёт $I(s)=I(-s)$. Следовательно,

$$
\boxed{\displaystyle
\lVert (U_a-U_b)f\rVert_2^2=2\bigl(1-e^{-|a-b|}\bigr)
\qquad (a,b\in\mathbb R).
}
$$

### Единственность решения

Если $x+2=2$, то $U_{x+2}$ и $U_2$ имеют один и тот же параметр, откуда $(U_{x+2}-U_2)f=0$. С другой стороны, функциональное исчисление даёт

$$
e^{-i(x+2)\lambda}-e^{-2i\lambda}
=e^{-2i\lambda}\bigl(e^{-ix\lambda}-1\bigr).
$$

Первый множитель имеет единичный модуль. Поэтому $\lVert(U_{x+2}-U_2)f\rVert_2^2=\lVert(U_x-U_0)f\rVert_2^2$, и доказанная формула даёт

$$
0=2\bigl(1-e^{-|x|}\bigr)
=2\int_0^{|x|} e^{-u}\,\mathrm du.
$$

Подынтегральная функция строго положительна, поэтому равенство возможно лишь при $|x|=0$. Значит, $x=0$. Обратно, $0+2=2$ в силу нейтральности нуля по сложению. Тем самым решение существует и единственно, а по определению разности

$$
\boxed{2-2=0.}\qquad\square
$$
