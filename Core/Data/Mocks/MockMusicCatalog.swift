// MockMusicCatalog.swift
// RubyTune — Core / Data / Mocks
//
// Static catalog used by the onboarding wizard and the Home placeholder
// while the backend isn't wired. Holds 3 artists, 3 albums and 9 songs
// with real Cloudinary cover URLs and Supabase audio URLs.
//
// Field names mirror the web/backend schema verbatim — nothing here is
// invented (`id`, `name`, `photoUrl`, `title`, `artistId`, `albumId`,
// `genreId`, `coverUrl`, `audioUrl`, `durationSeconds`, `lyrics`,
// `playCount`, `releaseYear`).

/// Type-safe namespace for the mock music catalog.
enum MockMusicCatalog {

    // MARK: - Artists

    static let artists: [MockArtist] = [
        MockArtist(
            id: "2pac",
            name: "2pac",
            photoUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776849665/8e15d9807f284d2b3d48ed6f52a251e1_ku4ng3.jpg"
        ),
        MockArtist(
            id: "joji",
            name: "Joji",
            photoUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776850836/95d00d2213d48f0b64d00a1d41aff013_t03ltt.jpg"
        ),
        MockArtist(
            id: "cigarettes-after-sex",
            name: "Cigarettes After Sex",
            photoUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998395/2a6716ae3c254e2cf2751557c8a120e8_aor2ic.jpg"
        )
    ]

    // MARK: - Albums

    static let albums: [MockAlbum] = [
        MockAlbum(
            id: "2pac-album",
            title: "All Eyez On Me",
            artistId: "2pac",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776851934/20fca9dba7273e792f63dbc4abd32088_qlbfjc.jpg",
            releaseYear: 1996
        ),
        MockAlbum(
            id: "joji-album",
            title: "Joji Collection",
            artistId: "joji",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776849109/1c41aece7535af902099e678fb9fe322_asdxyf.jpg",
            releaseYear: 2018
        ),
        MockAlbum(
            id: "cigarettes-after-sex-album",
            title: "Cigarettes After Sex Collection",
            artistId: "cigarettes-after-sex",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998449/560975fdec4ff836284d8b9599b25e32_zpjpa0.jpg",
            releaseYear: 2017
        )
    ]

    // MARK: - Songs

    static let songs: [MockSong] = [
        // — 2pac —
        MockSong(
            id: "2pac-all-eyez-on-me",
            title: "All Eyez On Me",
            artistId: "2pac",
            albumId: "2pac-album",
            genreId: "rap",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776851586/94f1464395d999800f9032a55c1aa195_a6rzis.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/2Pac%20%20All%20Eyez%20On%20Me.mp3",
            durationSeconds: 260,
            lyrics: """
            All eyez on me, todos los ojos sobre mí
            Camino entre sombras buscando la salida
            Ya no hay vuelta atrás, esta es mi historia
            Mi nombre escrito en piedra y en memoria

            Calles vacías que me vieron crecer
            Aprendí a luchar antes de aprender a correr
            Cada noche es una página más
            De un libro que nadie va a olvidar jamás

            Un brindis por los que ya no están
            Por los sueños que quedaron por sembrar
            Sigo de pie, no me voy a caer
            Hasta el último minuto vamos a vencer
            """,
            playCount: 12_540_000
        ),
        MockSong(
            id: "2pac-do-for-love",
            title: "Do For Love",
            artistId: "2pac",
            albumId: "2pac-album",
            genreId: "rap",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776851383/f451a13657fd22cd29143e74e59110d9_i90era.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/2Pac%20-%20Do%20For%20Love.mp3",
            durationSeconds: 250,
            lyrics: """
            Lo que hacemos por amor no tiene precio
            Una promesa quemándose despacio
            Te di mi tiempo, te di mi silencio
            Te di lo único que aún tenía en este espacio

            Caminamos juntos por avenidas rotas
            Sostuve tus lágrimas en las palmas de mi mano
            Bailamos descalzos sobre canciones cortas
            Y te juré que nada nos iba a hacer daño

            Ahora la noche es larga y el café está frío
            Pero todavía guardo tu voz en el bolsillo
            Si alguna vez vuelves, aquí estaré tranquilo
            Esperándote como esperé desde el principio
            """,
            playCount: 8_240_000
        ),
        MockSong(
            id: "2pac-jezebel",
            title: "Jezebel",
            artistId: "2pac",
            albumId: "2pac-album",
            genreId: "rap",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776849181/8c57a8827a9c7654357283aa2c7716b3_ticefc.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/2Pac%20ft%20Sade%20Jezebel.mp3",
            durationSeconds: 240,
            lyrics: """
            Jezebel, dueña de la madrugada
            Caminas como reina en una calle prestada
            Nadie te detiene, nadie te dice nada
            Una sonrisa y dejas la noche desarmada

            Tus ojos cuentan más de lo que callas
            Cada mirada es una pequeña batalla
            Te conocí en la luz roja de un semáforo
            Y desde entonces vivo en tu hemisferio raro

            Si vuelves, no preguntaré dónde estuviste
            Solo abriré la puerta, el café, el motor del coche
            Jezebel, dueña de mi mejor noche
            Te esperaré aunque digas que te fuiste
            """,
            playCount: 5_120_000
        ),
        // — Joji —
        MockSong(
            id: "joji-like-you-do",
            title: "Like You Do",
            artistId: "joji",
            albumId: "joji-album",
            genreId: "alternative",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776849446/8da3ad57145ef8056b1cc6e1a308d3e6_wrpgyi.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/Joji%20Like%20You%20Do.mp3",
            durationSeconds: 250,
            lyrics: """
            Nadie ríe como tú reías
            Nadie llena la sala como tú lo hacías
            Aprendí a vivir en piloto automático
            Pero todavía me detengo cuando suena tu disco

            La luna entra por la ventana sin pedir permiso
            Y me recuerda cada cosa que prometiste
            La taza vacía sobre la mesa se quedó
            Como un punto suspendido entre tú y yo

            Si te encuentro en otra vida lo prometo
            No volveré a esperar para decirte lo que siento
            Nadie ama como tú amabas
            Nadie deja huella sin querer dejarla
            """,
            playCount: 22_900_000
        ),
        MockSong(
            id: "joji-die-for-you",
            title: "Die For You",
            artistId: "joji",
            albumId: "joji-album",
            genreId: "alternative",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776851511/f2b5585fc9c1052d780a9fbf6247e1f1_exhm9u.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/Joji%20Die%20For%20You.mp3",
            durationSeconds: 210,
            lyrics: """
            Daría lo que queda por una noche más
            Una hora prestada al reloj que ya no está
            Camino entre tus sombras como si fueran mías
            Buscando la salida en mitad del día

            Tu nombre se quedó pegado en mi camisa
            En la voz baja del último que te vio sonreír
            Si la vida fuera justa pediría una repetida
            Solo para verte cruzar la puerta y volver a venir

            Moriría por ti aunque sea un poco
            Aunque sea apagar la luz y quedarme loco
            Moriría por ti, sin pedir destino
            Porque siempre supe que íbamos por el mismo camino
            """,
            playCount: 17_300_000
        ),
        MockSong(
            id: "joji-worldstar-money",
            title: "Worldstar Money",
            artistId: "joji",
            albumId: "joji-album",
            genreId: "alternative",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998643/670e0ac85d34f15e716db4a63a0b2a8c_vm2o2n.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/Joji%20worldstar%20money.mp3",
            durationSeconds: 160,
            lyrics: """
            Las luces no me hacen sentir nada esta noche
            El dinero pesa más cuando no hay nadie
            Subo al cuarto piso de mi propio reproche
            Y me quedo ahí mirando el aire

            Todos quieren un pedazo del show
            Pero nadie pregunta cómo estoy yo
            Conté los billetes y conté los días
            Y descubrí que las cuentas nunca cuadrarían

            Vendí mis horas como si fueran tuyas
            Compré silencio donde antes había bullicio
            Si alguien pregunta, dile que estoy bien
            Aunque sea una mentira para mantener el ritmo
            """,
            playCount: 9_870_000
        ),
        // — Cigarettes After Sex —
        MockSong(
            id: "cas-cry",
            title: "Cry",
            artistId: "cigarettes-after-sex",
            albumId: "cigarettes-after-sex-album",
            genreId: "dream-pop",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998488/629b5c10ff786993ea772d276ca55e1b_w27cns.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/CAS%20Cry.mp3",
            durationSeconds: 260,
            lyrics: """
            Llora si quieres, no hay nadie mirando
            La habitación es nuestra y el tiempo no importa
            La música repite el verso que nos une
            Aunque la canción algún día se acorta

            Tu pelo huele al verano que perdimos
            Tu mano dibuja palabras sobre mi espalda
            Llora si quieres y yo me quedo contigo
            Hasta que la última estrella se apaga

            Vivo despacio cada minuto que dura
            Como si fuera el último a propósito
            Porque cuando ya no estés, esta ternura
            Será todo lo que guarde sin esfuerzo
            """,
            playCount: 14_650_000
        ),
        MockSong(
            id: "cas-now-were-strangers",
            title: "Now Were Strangers",
            artistId: "cigarettes-after-sex",
            albumId: "cigarettes-after-sex-album",
            genreId: "dream-pop",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998509/82794da8028f86de7bd05d2e0ebb1602_zm8m6u.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/CAS%20Now%20Were%20Strangers.mp3",
            durationSeconds: 250,
            lyrics: """
            Ahora somos extraños con el mismo recuerdo
            Caminamos por la misma calle a horas distintas
            Nos saludamos con la mirada y seguimos derecho
            Como si jamás hubiéramos compartido la quinta

            Tu nombre se volvió un país lejano
            Una postal que nunca llega al buzón
            Tomo café donde me besabas la mano
            Y trato de no pensar en la conversación

            Me cuentan que estás bien, que sonríes a veces
            Que llevas el cabello distinto desde octubre
            Yo también estoy bien, aunque a veces parece
            Que la lluvia me encuentra justo donde antes me cubre
            """,
            playCount: 11_220_000
        ),
        MockSong(
            id: "cas-505",
            title: "505",
            artistId: "cigarettes-after-sex",
            albumId: "cigarettes-after-sex-album",
            genreId: "dream-pop",
            coverUrl: "https://res.cloudinary.com/dwkhnxmbz/image/upload/v1776998544/7267608cd3e2bcbc309ee5842e9ce0af_z5nvek.jpg",
            audioUrl: "https://wfhscsyxxaplzwsbijxp.supabase.co/storage/v1/object/public/songs/CAS%20-505.mp3",
            durationSeconds: 230,
            lyrics: """
            Habitación 505, otra vez, otra vez
            La llave gira y entro a un lugar que ya no es
            La cama tiene la forma de la última noche
            Y la cortina mueve los recuerdos al alba

            Voy a llamarte para no decir nada
            Solo escuchar la línea hasta que se corte sola
            Te imagino caminando hacia la entrada
            Con el abrigo gris y la luz por aureola

            Si vuelvo a esta habitación es porque sigo
            Buscando la versión nuestra que no se rindió
            Habitación 505, mi último testigo
            De todo lo que el reloj nos prometió
            """,
            playCount: 7_640_000
        )
    ]

    // MARK: - Lookups

    /// Returns the artist with the given id, if present.
    static func artist(id: String) -> MockArtist? {
        artists.first(where: { $0.id == id })
    }

    /// Returns the song with the given id, if present.
    static func song(id: String) -> MockSong? {
        songs.first(where: { $0.id == id })
    }

    /// Returns every song belonging to the given artist.
    static func songs(byArtistId artistId: String) -> [MockSong] {
        songs.filter { $0.artistId == artistId }
    }

    /// Picks a random song among the given artists. Returns `nil` only when
    /// none of the artists have songs in the catalog.
    static func randomSong(amongArtistIds ids: [String]) -> MockSong? {
        let pool = songs.filter { ids.contains($0.artistId) }
        return pool.randomElement()
    }
}
