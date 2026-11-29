app.jar: Wcl.kt
	kotlinc Wcl.kt -include-runtime -d app.jar

test: app.jar
	RUN="java -jar app.jar" bash test.sh

clean:
	rm -f app.jar

.PHONY: test clean
