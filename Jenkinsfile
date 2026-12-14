pipeline {
    // Étape 1 : agent global et variables d'environnement
    agent any

    environment {
        CONTAINER_ID   = ''                                    // rempli au stage Run
        SUM_PY_PATH    = "${WORKSPACE}/sum.py"                 // sum.py, récupéré du dépôt GitHub
        DIR_PATH       = "${WORKSPACE}"                        // dossier qui contient le Dockerfile
        TEST_FILE_PATH = "${WORKSPACE}/test_variables.txt"     // valeurs de test
        IMAGE_NAME     = 'sum-app'                             // nom de l'image construite
    }

    stages {
        // Récupération du projet depuis le dépôt GitHub
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/elfried96/projet-final-docker-jenkins.git'
            }
        }

        // Étape 2 : construction de l'image
        stage('Build') {
            steps {
                sh "docker build -t ${IMAGE_NAME} \"${DIR_PATH}\""
            }
        }

        // Étape 3 : lancement du conteneur et récupération de son identifiant
        stage('Run') {
            steps {
                script {
                    def output = sh(script: "docker run -d ${IMAGE_NAME}", returnStdout: true)
                    def lines = output.split('\n')
                    CONTAINER_ID = lines[-1].trim()
                    echo "Conteneur lancé : ${CONTAINER_ID}"
                }
            }
        }

        // Étape 4 : tests de sum.py dans le conteneur
        stage('Test') {
            steps {
                script {
                    def testLines = readFile(TEST_FILE_PATH).split('\n')

                    for (line in testLines) {
                        line = line.trim()                     // retire aussi un éventuel \r
                        if (!line) { continue }                // ignore les lignes vides

                        def vars = line.split(' ')
                        def arg1 = vars[0]
                        def arg2 = vars[1]
                        def expectedSum = vars[2].toFloat()

                        def output = sh(script: "docker exec ${CONTAINER_ID} python /app/sum.py ${arg1} ${arg2}", returnStdout: true)
                        def result = output.split('\n')[-1].trim().toFloat()

                        if (result == expectedSum) {
                            echo "OK : ${arg1} + ${arg2} = ${result}"
                        } else {
                            error "ECHEC : ${arg1} + ${arg2} donne ${result}, attendu ${expectedSum}"
                        }
                    }
                }
            }
        }

        // Étape 6 : publication sur Docker Hub (jeton rangé dans les Credentials Jenkins)
        stage('Deploy') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'DOCKER_USER',
                                                  passwordVariable: 'DOCKER_PASS')]) {
                    sh 'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin'
                    sh 'docker tag "$IMAGE_NAME" "$DOCKER_USER/$IMAGE_NAME:latest"'
                    sh 'docker push "$DOCKER_USER/$IMAGE_NAME:latest"'
                    sh 'docker logout'                         // efface le jeton du disque
                }
            }
        }
    }

    // Étape 5 : toujours arrêter et supprimer le conteneur
    post {
        always {
            script {
                if (CONTAINER_ID) {
                    sh "docker stop ${CONTAINER_ID}"
                    sh "docker rm ${CONTAINER_ID}"
                }
            }
        }
    }
}
